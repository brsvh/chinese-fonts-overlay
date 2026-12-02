(define-module (chinese-fonts-overlay pages preview images)
  #:use-module (chinese-fonts-overlay pages util)
  #:use-module (chinese-fonts-overlay pages preview inspect)
  #:use-module (chinese-fonts-overlay pages preview samples)
  #:use-module (ice-9 format)
  #:use-module (ice-9 match)
  #:use-module (ice-9 threads)
  #:use-module (json)
  #:use-module (srfi srfi-1)
  #:export (render-jobs prepare-previews render-preview-batch))

(define (render-jobs jobs)
  "Render tab-separated JOBS and record unsupported samples; raise on failure."
  (unless (null? jobs)
    (let* ((outputs (map last jobs))
           (port (mkstemp
                  (string-append
                   (nonempty-env "TMPDIR" "/tmp")
                   "/font-site-jobs-XXXXXX")))
           (file (port-filename port)))
      (dynamic-wind
        (lambda () #t)
        (lambda ()
          (set-port-encoding! port "UTF-8")
          (for-each
           (lambda (fields)
             (when (any (lambda (field)
                          (string-any (char-set #\tab #\newline #\return)
                                      field))
                        fields)
               (error "Unexpected tab/newline in sample metadata"))
             (display (string-join fields "\t") port)
             (newline port))
           jobs)
          (close-port port)
          (for-each
           (lambda (line)
             (unless (string-null? line)
               (match (string-split line #\tab)
                 (("skip" path)
                  (unless (member path outputs)
                    (error "Unexpected renderer output path" path))
                  (write-text (string-append path ".unsupported") ""))
                 (_ (error "Unexpected renderer result" line)))))
           (string-split
            (capture
             (native-tool "FONT_PAGES_RENDERER" "render-font-samples")
             file)
            #\newline))
          (for-each
           (lambda (path)
             (unless (or (file-exists? path)
                         (file-exists? (string-append path ".unsupported")))
               (error "Renderer produced no result" path)))
           outputs))
        (lambda ()
          (unless (port-closed? port)
            (close-port port))
          (when (file-exists? file)
            (delete-file file)))))))

(define (package-languages package record)
  "Select package languages applicable to RECORD, including symbol samples."
  (let ((tags (catalog-languages (jarray (jref package "languages")))))
    (if (and (not (any (lambda (tag) (assoc tag (jref record "samples"))) tags))
             (assoc "unknown" (jref record "samples")))
        (append tags '("unknown"))
        tags)))

(define (stage-image source digest staging previous)
  "Link an intact prior image or copy SOURCE with DIGEST into STAGING."
  (let* ((relative (string-append "images/" digest ".webp"))
         (target (string-append staging "/" relative))
         (old (and previous (string-append previous "/" relative))))
    (unless (file-exists? target)
      (mkdir-p (dirname target))
      (if (and old (file-exists? old) (string=? digest (file-digest old)))
          (catch 'system-error
                 (lambda () (link old target))
                 (lambda _ (copy-file source target)))
          (copy-file source target)))))

(define (collect-image! record tag image-cache images jobs)
  "Register one face/language image and enqueue uncached rendering work."
  (let ((index (jref (jref record "samples") tag)))
    (when index
      (let* ((text (list-ref (candidates tag) index))
             (key (list (jref record "key") tag index))
             (identity
              (string-append
               "["
               (string-join
                (map scm->json-string (list (jref record "key") tag text))
                ", ")
               "]"))
             (digest (text-digest identity))
             (path (string-append
                    image-cache
                    "/"
                    (substring digest 0 2)
                    "/"
                    digest
                    ".webp")))
        (unless (hash-ref images key)
          (hash-set! images key (list path index))
          (unless (or (file-exists? path)
                      (file-exists? (string-append path ".unsupported")))
            (mkdir-p (dirname path))
            (let* ((coordinates (jref record "variations"))
                   (variations
                    (if (null? coordinates)
                        "-"
                        (string-join
                         (map (lambda (entry)
                                (format #f "~a=~a" (car entry) (cdr entry)))
                              coordinates)
                         ",")))
                   (job (list (jref record "file")
                              (number->string (jref record "index"))
                              variations
                              tag
                              text
                              path)))
              (hash-set!
               jobs
               (jref record "key")
               (cons job (hash-ref jobs (jref record "key") '()))))))))))

(define (validate-package-languages packages)
  "Verify that every language tag across PACKAGES has sample definitions."
  (for-each
   (lambda (package)
     (let ((languages (jref package "languages")))
       (unless (vector? languages)
         (error "Expected languages array for package" (jref package "id")))
       (for-each
        (lambda (tag)
          (unless (and (string? tag) (assoc tag (force samples)))
            (error "Missing language samples" tag)))
        (vector->list languages))))
   packages))

(define (collect-packages! packages render-path-of cache inspection
                           image-cache records images jobs)
  "Inspect fonts for PACKAGES and enqueue missing sample rendering jobs."
  (for-each
   (lambda (package)
     (let* ((id (jref package "id"))
            (faces (font-records (render-path-of package) cache inspection)))
       (hash-set! records id faces)
       (for-each
        (lambda (record)
          (for-each
           (lambda (tag) (collect-image! record tag image-cache images jobs))
           (package-languages package record)))
        faces)))
   packages))

(define (render-batches jobs images)
  "Render JOBS with at most four subprocesses and propagate worker failures."
  (let ((batches (make-vector 4 '()))
        (groups
         (sort (hash-map->list (lambda (key value) value) jobs)
               (lambda (a b) (> (length a) (length b))))))
    (for-each
     (lambda (group)
       (let* ((indexes (list 0 1 2 3))
              (index (car (sort indexes
                                (lambda (a b)
                                  (< (length (vector-ref batches a))
                                     (length (vector-ref batches b))))))))
         (vector-set! batches index (append group (vector-ref batches index)))))
     groups)
    (format
     #t
     "Rendering ~a new samples for ~a face/language combinations.~%"
     (apply + (map length (vector->list batches)))
     (hash-count (const #t) images))
    (force-output)
    ;; n-par-map joins workers but does not propagate their exceptions.
    (for-each
     (lambda (failure) (when failure (apply throw failure)))
     (n-par-map
      4
      (lambda (batch)
        (catch #t
               (lambda () (render-jobs batch) #f)
               (lambda failure failure)))
      (vector->list batches)))))

(define (records-digest directory)
  "Return a combined digest over all per-package JSON records under DIRECTORY."
  (let ((files (files-under (string-append directory "/packages"))))
    (text-digest
     (object->string
      (map (lambda (file)
             (cons (substring file (+ 1 (string-length directory)))
                   (file-digest file)))
           files)))))

(define (verified-images destination stamp)
  "Index previously published image digests and their pixel dimensions."
  (let ((verified (make-hash-table)))
    (when (and destination stamp
               (file-exists? (string-append destination "/packages"))
               (file-exists? stamp)
               (equal? (read-text stamp) (records-digest destination)))
      (for-each
       (lambda (file)
         (let ((record (read-json file)))
           (for-each
            (lambda (face)
              (for-each
               (lambda (sample)
                 (let ((value (cdr sample)))
                   (hash-set!
                    verified
                    (vector-ref value 0)
                    (vector (vector-ref value 1) (vector-ref value 2)))))
               (jref face "samples")))
            (jarray (jref record "faces")))))
       (files-under (string-append destination "/packages"))))
    verified))

(define (publish-images images verified destination staging)
  "Validate and stage cached images, returning compact sample tuples."
  (let ((public (make-hash-table)))
    (hash-for-each
     (lambda (key value)
       (match value
         ((path index)
          (when (file-exists? path)
            (let* ((digest (file-digest path))
                   (size (if (and destination
                                  (hash-ref verified digest)
                                  (file-exists?
                                   (string-append destination "/images/"
                                                  digest ".webp")))
                             (hash-ref verified digest)
                             (validate-image path))))
              (stage-image path digest staging destination)
              (hash-set!
               public
               key
               (if (zero? index)
                   (vector digest (vector-ref size 0) (vector-ref size 1))
                   (vector digest (vector-ref size 0) (vector-ref size 1)
                           index))))))))
     images)
    public))

(define (face-preview package record public)
  "Build the compact language sample map for one font RECORD."
  (let ((available
         (filter-map
          (lambda (tag)
            (let* ((index (jref (jref record "samples") tag))
                   (image (and index
                               (hash-ref
                                public
                                (list (jref record "key") tag index)))))
              (and image (cons tag image))))
          (package-languages package record))))
    `(("name" . ,(jref record "name"))
      ("family" . ,(jref record "family"))
      ("weight" . ,(let ((weight (jref record "weight")))
                     (if (integer? weight) (inexact->exact weight) weight)))
      ("style" . ,(jref record "style"))
      ("samples" . ,available)
      ("defaultLanguage" . ,(default-language available)))))

(define (package-record package faces)
  "Build the persisted compact preview record for PACKAGE and its FACES."
  (let ((id (jref package "id"))
        (preview-key (jref package "previewKey")))
    `(("schema" . 1)
      ("package" . ,id)
      ,@(if (string? preview-key) `(("previewKey" . ,preview-key)) '())
      ("faces" . ,(list->vector faces)))))

(define (write-preview-records! packages records public staging)
  "Write per-package compact preview JSON files beneath STAGING."
  (for-each
   (lambda (package)
     (let* ((id (jref package "id"))
            (faces (map (lambda (record)
                          (face-preview package record public))
                        (hash-ref records id)))
            (file (string-append staging "/" (package-preview-path id))))
       (mkdir-p (dirname file))
       (write-json file (package-record package faces))))
   packages))

(define (resolve-output-path path)
  "Resolve PATH through its deepest existing ancestor without creating it."
  (let* ((trimmed (string-trim-right path #\/))
         (normalized (if (string-null? trimmed) "/" trimmed)))
    (if (file-exists? normalized)
        (canonicalize-path normalized)
        (let ((parent (dirname normalized))
              (name (basename normalized)))
          (if (equal? parent normalized)
              normalized
              (in-vicinity (resolve-output-path parent) name))))))

(define (validation-stamp-file image-cache inspection output)
  "Key the per-build validation stamp inside IMAGE-CACHE by target OUTPUT."
  (in-vicinity image-cache
               (string-append "validated-" inspection "-"
                              (text-digest (resolve-output-path output)))))

(define (prepare-previews catalog selected cache staging
                          previous-output inspection)
  "Write previews into owned STAGING, reusing CACHE and PREVIOUS-OUTPUT.
The caller publishes or discards STAGING as part of the complete site build."
  (let* ((packages (jarray (jref catalog "packages")))
         (identifiers (map (lambda (package) (jref package "id")) packages))
         (records (make-hash-table))
         (images (make-hash-table))
         (jobs (make-hash-table))
         (renderer (native-tool "FONT_PAGES_RENDERER" "render-font-samples"))
         (renderer-id
          (text-digest (string-append (file-digest renderer) ":"
                                     (capture renderer "--encoder-version"))))
         (image-cache (string-append cache "/language-images/" renderer-id))
         (validation-stamp
          (validation-stamp-file image-cache inspection previous-output)))
    (unless (equal? (sort (map car selected) string<?)
                    (sort identifiers string<?))
      (error "Preview selection must match the complete catalog"))
    (validate-package-languages packages)
    (mkdir-p (string-append staging "/images"))
    (mkdir-p (string-append staging "/packages"))
    (collect-packages! packages
                       (lambda (package)
                         (jref (jref selected (jref package "id"))
                               "renderPath"))
                       cache inspection image-cache records images jobs)
    (render-batches jobs images)
    (let ((public
           (publish-images
            images
            (verified-images previous-output validation-stamp)
            previous-output
            staging)))
      (write-preview-records! packages records public staging)
      (atomic-write validation-stamp
                    (lambda (file) (write-text file (records-digest staging))))
      (format #t "Prepared all ~a packages with ~a language samples.~%"
              (length packages) (hash-count (const #t) public)))))

(define (validate-batch-spec spec)
  "Validate a standalone render-preview-batch SPEC vector upfront."
  (unless (vector? spec)
    (error "Expected JSON array for preview batch spec"))
  (let ((packages (vector->list spec))
        (seen (make-hash-table)))
    (when (null? packages)
      (error "Expected non-empty preview batch spec"))
    (for-each
     (lambda (package)
       (unless (list? package)
         (error "Expected JSON object in preview batch spec"))
       (let ((id (jref package "id"))
             (render-path (jref package "renderPath"))
             (key-entry (assoc "previewKey" package)))
         (package-preview-path id)
         (when (hash-ref seen id)
           (error "Duplicate package identifier in preview batch spec" id))
         (hash-set! seen id #t)
         (unless (and (string? render-path) (not (string-null? render-path)))
           (error "Invalid renderPath in preview batch spec" id))
         (when (and key-entry (not (valid-digest? (cdr key-entry))))
           (error "Invalid previewKey in preview batch spec" id))))
     packages)
    (validate-package-languages packages)
    packages))

(define (render-preview-batch spec destination)
  "Render standalone preview images and JSON records for SPEC into DESTINATION."
  (let ((target (and (string? destination)
                     (string-trim-right destination #\/))))
    (when (or (not target)
              (string-null? target)
              (member (basename target) '("." ".." "/")))
      (error "Invalid preview batch destination" destination))
    (let ((existing (false-if-exception (lstat target))))
      (when (and existing (not (eq? 'directory (stat:type existing))))
        (error "Preview batch destination is not a directory" target)))
    (let* ((packages (validate-batch-spec spec))
           (records (make-hash-table))
           (images (make-hash-table))
           (jobs (make-hash-table))
           (cache (temporary-directory (nonempty-env "TMPDIR" "/tmp")))
           (image-cache (string-append cache "/images"))
           (inspection "batch"))
      (dynamic-wind
        (lambda () #t)
        (lambda ()
          (collect-packages! packages
                             (lambda (package) (jref package "renderPath"))
                             cache inspection image-cache records images jobs)
          (render-batches jobs images)
          (replace-directory! target
            (lambda (staging)
              (mkdir-p (string-append staging "/images"))
              (mkdir-p (string-append staging "/packages"))
              (let ((public
                     (publish-images images (make-hash-table) #f staging)))
                (write-preview-records! packages records public staging)
                (format #t "Rendered ~a packages with ~a language samples.~%"
                        (length packages) (hash-count (const #t) public))))))
        (lambda () (delete-tree cache))))))
