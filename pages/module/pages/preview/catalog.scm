(define-module (chinese-fonts-overlay pages preview catalog)
  #:use-module (chinese-fonts-overlay pages util)
  #:use-module (chinese-fonts-overlay pages preview samples)
  #:use-module ((chinese-fonts-overlay pages presentation layout)
                #:select (source-repository))
  #:use-module (json)
  #:use-module (srfi srfi-1)
  #:use-module (web uri)
  #:export (load-preview-records
            index-package-details!))

(define (validate-sample-entry id tag value allowed)
  "Validate one compact preview sample entry #(digest width height [index])."
  (unless (and (string? tag) (member tag allowed))
    (error "Unexpected preview sample language" id tag))
  (language-label tag)
  (unless (and (vector? value)
               (or (= (vector-length value) 3)
                   (= (vector-length value) 4)))
    (error "Invalid preview sample entry" id tag value))
  (let ((digest (vector-ref value 0))
        (width (vector-ref value 1))
        (height (vector-ref value 2))
        (index (if (= (vector-length value) 4) (vector-ref value 3) 0)))
    (unless (and (valid-digest? digest)
                 (exact-integer? width) (> width 0)
                 (exact-integer? height) (> height 0)
                 (exact-integer? index) (<= 0 index)
                 (< index (length (candidates tag))))
      (error "Invalid preview sample values" id tag value))))

(define (validate-face-record id face allowed)
  "Validate one FACE entry inside package ID's preview record."
  (unless (list? face)
    (error "Invalid preview face record" id))
  (let ((name (jref face "name"))
        (weight (jref face "weight"))
        (style (jref face "style"))
        (samples (jref face "samples"))
        (default-lang (jref face "defaultLanguage")))
    (unless (and (string? name)
                 (real? weight) (finite? weight)
                 (member style '("normal" "italic"))
                 (list? samples))
      (error "Invalid preview face fields" id))
    (let ((seen '()))
      (for-each
       (lambda (entry)
         (unless (pair? entry)
           (error "Invalid preview sample map" id))
         (let ((tag (car entry)))
           (when (member tag seen)
             (error "Duplicate preview sample language" id tag))
           (set! seen (cons tag seen))
           (validate-sample-entry id tag (cdr entry) allowed)))
       samples))
    (if (null? samples)
        (unless (eq? default-lang 'null)
          (error "Expected null defaultLanguage for empty samples" id))
        (unless (and (string? default-lang) (assoc default-lang samples))
          (error "Invalid preview defaultLanguage" id default-lang)))))

(define (validate-preview-record package record)
  "Validate a compact per-package preview RECORD against PACKAGE metadata."
  (let* ((id (jref package "id"))
         (allowed
          (delete-duplicates
           (append (catalog-languages (jarray (jref package "languages")))
                   '("unknown")))))
    (unless (and (list? record)
                 (equal? (jref record "schema") 1)
                 (equal? (jref record "package") id))
      (error "Invalid preview record identity" id))
    (let ((key-entry (assoc "previewKey" record)))
      (when (and key-entry (not (valid-digest? (cdr key-entry))))
        (error "Invalid previewKey in preview record" id)))
    (let ((faces (jref record "faces")))
      (unless (and (vector? faces) (> (vector-length faces) 0))
        (error "Invalid preview record faces" id))
      (for-each
       (lambda (face) (validate-face-record id face allowed))
       (vector->list faces)))
    record))

(define (load-preview-records catalog directory)
  "Load and validate per-package preview records for CATALOG from DIRECTORY."
  (let ((info (and (string? directory)
                   (not (string-null? directory))
                   (false-if-exception (stat directory)))))
    (unless (and info (eq? 'directory (stat:type info)))
      (error "Missing preview state directory" directory)))
  (map (lambda (package)
         (let* ((id (jref package "id"))
                (file (preview-record-file directory id)))
           (cons id (validate-preview-record package (read-json file)))))
       (jarray (jref catalog "packages"))))

(define (merge object fields)
  "Return OBJECT extended with the public FIELDS."
  (fold (lambda (entry result) (jset result (car entry) (cdr entry)))
        object
        fields))

(define (license-categories licenses)
  "Retain explicit free and proprietary choices, without classifying unknowns."
  (delete-duplicates
   (map (lambda (license)
          (let ((free (jref license "free" 'null)))
            (cond
             ((eq? free #t) "open")
             ((eq? free #f) "proprietary")
             (else "unknown"))))
        (if (null? licenses) '(()) licenses))))

(define (write-package-detail! package faces cover assets-dir assets-prefix)
  "Write one compact per-package JSON in ASSETS-DIR and return its public URL."
  (let* ((version (if (string-null? (jref package "version"))
                      "未知"
                      (jref package "version")))
         (long-desc (jref package "longDescription"))
         (info
          `(("desc" . ,(jref package "description"))
            ,@(if (string-null? long-desc) '() `(("long" . ,long-desc)))
            ("ver" . ,version)
            ("styles" . ,(jref package "styleNames"))
            ("langs" . ,(jref package "languages"))))
         (payload
          `(("cover" . ,(jref cover "samples"))
            ("faces"
             . ,(list->vector
                 (map (lambda (face)
                        `(("n" . ,(jref face "name"))
                          ("s" . ,(jref face "samples"))))
                      faces)))
            ("info" . ,info)))
         (content (scm->json-string payload))
         (relative (string-append "packages/" (text-digest content) ".json"))
         (path (string-append assets-dir "/" relative)))
    (unless (file-exists? path) (write-text path content))
    (string-append assets-prefix relative)))

(define (cover-default-language samples)
  "Prefer the default preview filter language (zh-cn) when available in SAMPLES."
  (if (assoc "zh-cn" samples)
      "zh-cn"
      (default-language samples)))

(define (cover-face name faces)
  "Choose the closest regular face for each language, without changing samples."
  (define (rank face)
    (+ (abs (- (jref face "weight" 400) 400))
       (if (equal? (jref face "style") "normal") 0 1000)))
  (let ((samples
         (fold (lambda (face samples)
                 (fold (lambda (entry result)
                         (if (assoc (car entry) result)
                             result
                             (append result (list entry))))
                       samples
                       (jref face "samples")))
               '()
               (stable-sort faces (lambda (a b) (< (rank a) (rank b)))))))
    `(("name" . ,name)
      ("samples" . ,samples)
      ("defaultLanguage" . ,(cover-default-language samples)))))

(define (catalog-entry package catalog faces cover revision assets-dir
                       assets-prefix)
  "Join reviewed package facts, previews and a permanent source URL."
  (let* ((source (jref package "source"))
         (path (string-join
                (map uri-encode (string-split (jref source "path") #\/))
                "/"))
         (enriched
          (merge package
                 `(("faces" . ,(list->vector faces))
                   ("cover" . ,cover)
                   ("licenseCategories"
                    . ,(list->vector
                        (license-categories (jarray (jref package "licenses")))))
                   ("source" . ,(jset source
                                      "url"
                                      (string-append
                                       source-repository
                                       "/blob/"
                                       revision
                                       "/"
                                       path)))
                   ("licenseCostName" . ,(jref (jref catalog "licenseCostLabels")
                                               (jref package "licenseCost")))
                   ("languageNames"
                    . ,(list->vector
                        (map language-label
                             (jarray (jref package "languages")))))
                   ("styleNames"
                    . ,(list->vector
                        (map (lambda (style)
                               (jref (jref catalog "styleLabels") style))
                             (jarray (jref package "styles")))))))))
    (jset enriched
          "packageUrl"
          (write-package-detail! enriched faces cover assets-dir
                                 assets-prefix))))

(define (index-package-details! catalog rendered-previews
                                assets-dir assets-prefix revision)
  "Write per-package detail JSONs in ASSETS-DIR and enrich CATALOG for rendering."
  (let ((raw (jarray (jref catalog "packages"))))
    (unless (equal? (sort (map car rendered-previews) string<?)
                    (sort (map (lambda (p) (jref p "id")) raw) string<?))
      (error "Expected previews for every font package"))
    (mkdir-p (string-append assets-dir "/packages"))
    (let* ((packages
            (map (lambda (package)
                   (let* ((preview (jref rendered-previews (jref package "id")))
                          (faces (jarray (jref preview "faces")))
                          (cover
                           (cover-face (jref package "displayName") faces)))
                     (catalog-entry package catalog faces cover revision
                                    assets-dir assets-prefix)))
                 raw))
           (languages
            (prioritize-entries
             '("zh-cn" "en" "zh-tw" "zh-hk" "ja" "ko")
             (map (lambda (key) (cons key (language-label key)))
                  (sort (delete-duplicates
                         (append-map
                          (lambda (p)
                            (catalog-languages (jarray (jref p "languages"))))
                          packages))
                        string<?)))))
      (merge catalog
             `(("sourceRevision" . ,revision)
               ("languageLabels" . ,languages)
               ("packages" . ,(list->vector packages)))))))
