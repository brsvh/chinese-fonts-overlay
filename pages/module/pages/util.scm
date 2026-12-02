(define-module (chinese-fonts-overlay pages util)
  #:use-module (json)
  #:use-module (gcrypt hash)
  #:use-module (gcrypt base16)
  #:use-module (ice-9 ftw)
  #:use-module (ice-9 popen)
  #:use-module (ice-9 regex)
  #:use-module (ice-9 textual-ports)
  #:use-module (rnrs bytevectors)
  #:use-module (srfi srfi-1)
  #:export (jref
            jset
            jarray
            prioritize-entries
            read-json
            write-json
            read-text
            write-text
            mkdir-p
            delete-tree
            files-under
            file-digest
            fingerprint
            native-tool
            nonempty-env
            text-digest
            valid-digest?
            valid-revision?
            package-preview-path
            preview-record-file
            run
            capture
            temporary-directory
            replace-directory!
            atomic-write))

(define* (jref object key #:optional (fallback #f))
  "Read KEY from a JSON object alist, or return FALLBACK."
  (let ((entry (assoc key object)))
    (if entry (cdr entry) fallback)))

(define (jset object key value)
  "Return a new object with KEY set to VALUE, preserving field order."
  (if (assoc key object)
      (map (lambda (entry)
             (if (equal? (car entry) key) (cons key value) entry))
           object)
      (append object (list (cons key value)))))

(define (jarray value)
  "Return a list view of a JSON array."
  (if (vector? value) (vector->list value) value))

(define (prioritize-entries keys entries)
  "Place present KEYS first, retaining the remaining entries' stable order."
  (append
   (filter-map (lambda (key) (assoc key entries)) keys)
   (remove (lambda (entry) (member (car entry) keys)) entries)))

(define (read-json file)
  "Read UTF-8 JSON from FILE, preserving object field order."
  (call-with-input-file
      file
    (lambda (port)
      (set-port-encoding! port "UTF-8")
      (json->scm port #:ordered #t))))

(define (write-json file value)
  "Write VALUE as UTF-8 JSON followed by a newline."
  (write-text file (string-append (scm->json-string value) "\n")))

(define (read-text file)
  "Read FILE as UTF-8 text."
  (call-with-input-file
      file
    (lambda (port) (set-port-encoding! port "UTF-8") (get-string-all port))))

(define (write-text file text)
  "Replace FILE with UTF-8 TEXT."
  (call-with-output-file
      file
    (lambda (port) (set-port-encoding! port "UTF-8") (display text port))))

(define (mkdir-p path)
  "Create PATH and any missing parent directories safely under concurrency."
  (unless (file-exists? path)
    (let ((parent (dirname path)))
      (unless (equal? parent path)
        (mkdir-p parent)))
    (catch 'system-error
      (lambda () (mkdir path))
      (lambda args
        (unless (and (= (system-error-errno args) EEXIST)
                     (let ((info (false-if-exception (stat path))))
                       (and info (eq? 'directory (stat:type info)))))
          (apply throw args))))))

(define (delete-tree path)
  "Remove the owned tree at PATH without following directory symlinks."
  (let ((info (false-if-exception (lstat path))))
    (when info
      (if (eq? 'directory (stat:type info))
          (let ((entries
                 (scandir path
                          (lambda (name) (not (member name '("." "..")))))))
            (when entries
              (for-each
               (lambda (name) (delete-tree (string-append path "/" name)))
               entries)
              (rmdir path)))
          (delete-file path)))))

(define (files-under path)
  "List regular files beneath PATH in sorted order, following symlinks safely."
  (let walk ((directory path) (visited '()))
    (let ((info (false-if-exception (stat directory))))
      (if (or (not info) (not (eq? 'directory (stat:type info))))
          '()
          (let ((key (cons (stat:dev info) (stat:ino info))))
            (if (member key visited)
                '()
                (let ((entries (scandir directory
                                        (lambda (name)
                                          (not (member name '("." ".."))))
                                        string<?)))
                  (if (not entries)
                      '()
                      (append-map
                       (lambda (name)
                         (let* ((file (string-append directory "/" name))
                                (entry (false-if-exception (stat file))))
                           (cond
                            ((not entry) '())
                            ((eq? 'directory (stat:type entry))
                             (walk file (cons key visited)))
                            ((eq? 'regular (stat:type entry))
                             (list file))
                            (else '()))))
                       entries)))))))))

(define (file-digest file)
  "Return the lowercase SHA256 digest of the bytes in FILE."
  (bytevector->base16-string (file-sha256 file)))

(define (text-digest text)
  "Return the lowercase SHA256 digest of UTF-8 TEXT."
  (bytevector->base16-string (sha256 (string->utf8 text))))

(define package-id-regexp
  (make-regexp "^([a-z0-9][a-z0-9_-]*)\\.([a-z0-9][a-z0-9_+-]*)$"))

(define (hex-string? value expected-length)
  "Check whether VALUE is a lowercase ASCII hex string of EXPECTED-LENGTH."
  (and (string? value)
       (= (string-length value) expected-length)
       (string-every
        (lambda (ch)
          (or (and (char>=? ch #\0) (char<=? ch #\9))
              (and (char>=? ch #\a) (char<=? ch #\f))))
        value)))

(define (valid-digest? value)
  "Check whether VALUE is a lowercase 64-character SHA256 hex digest."
  (hex-string? value 64))

(define (valid-revision? value)
  "Check whether VALUE is a full lowercase 40-character Git commit SHA."
  (hex-string? value 40))

(define (package-preview-path id)
  "Return the relative preview-state JSON path for package ID."
  (let ((found (and (string? id)
                    (not (string-index id #\nul))
                    (regexp-exec package-id-regexp id))))
    (unless found
      (error "Invalid font package identifier" id))
    (string-append "packages/"
                   (match:substring found 1)
                   "/"
                   (match:substring found 2)
                   ".json")))

(define (preview-record-file directory id)
  "Resolve and verify the regular preview JSON file for ID inside DIRECTORY."
  (unless (and (string? directory) (not (string-null? directory)))
    (error "Missing preview state directory" directory))
  (let* ((trimmed (string-trim-right directory #\/))
         (base (if (string-null? trimmed) "/" trimmed))
         (relative (package-preview-path id))
         (parts (string-split relative #\/))
         (packages-dir (in-vicinity base (car parts)))
         (vendor-dir (in-vicinity packages-dir (cadr parts)))
         (file (in-vicinity vendor-dir (caddr parts)))
         (root-info (false-if-exception (stat base))))
    (unless (and root-info (eq? 'directory (stat:type root-info)))
      (error "Missing preview state directory" directory))
    (for-each
     (lambda (dir)
       (let ((info (false-if-exception (lstat dir))))
         (unless info
           (error "Missing preview record" id file))
         (unless (eq? 'directory (stat:type info))
           (error "Invalid preview record directory" id dir))))
     (list packages-dir vendor-dir))
    (let ((info (false-if-exception (lstat file))))
      (unless info
        (error "Missing preview record" id file))
      (unless (eq? 'regular (stat:type info))
        (error "Preview record must be a regular file" id file))
      file)))

(define (run . args)
  "Execute the argument vector ARGS and fail on a nonzero exit status."
  (let ((status (apply system* args)))
    (unless (zero? status)
      (error "Command failed" args status))))

(define (capture . args)
  "Capture UTF-8 stdout from ARGS; propagate a nonzero exit status."
  (let ((port (apply open-pipe* OPEN_READ args)))
    (dynamic-wind
      (lambda () #t)
      (lambda ()
        (set-port-encoding! port "UTF-8")
        (let* ((text (get-string-all port))
               (pipe port)
               (status (begin (set! port #f) (close-pipe pipe))))
          (unless (zero? status)
            (error "Command failed" args status))
          text))
      (lambda ()
        (when port
          (false-if-exception (close-pipe port)))))))

(define (temporary-directory parent)
  "Create and return a private temporary directory under PARENT."
  (mkdir-p parent)
  (mkdtemp (string-append parent "/.font-site-XXXXXX")))

(define (replace-directory! output populate!)
  "Populate a new directory and install it at OUTPUT, retaining a recoverable
backup if restoring the previous directory fails."
  (let ((target (and (string? output) (string-trim-right output #\/))))
    (when (or (not target)
              (string-null? target)
              (member (basename target) '("." ".." "/")))
      (error "Invalid output directory" output))
    (let ((existing (false-if-exception (lstat target))))
      (when (and existing (not (eq? 'directory (stat:type existing))))
        (error "Output path is not a directory" target)))
    (let* ((temporary (temporary-directory (dirname target)))
           (staging (string-append temporary "/new"))
           (backup (string-append temporary "/previous"))
           (installed? #f))
      (dynamic-wind
        (lambda () #t)
        (lambda ()
          (mkdir staging)
          (populate! staging)
          (when (false-if-exception (lstat target))
            (rename-file target backup))
          (catch 'system-error
            (lambda () (rename-file staging target) (set! installed? #t))
            (lambda args
              (when (false-if-exception (lstat backup))
                (rename-file backup target))
              (apply throw args))))
        (lambda ()
          (if (and (not installed?) (false-if-exception (lstat backup)))
              (format (current-error-port)
                      "Previous output retained at ~a~%" backup)
              (delete-tree temporary)))))))

(define (atomic-write file writer)
  "Replace FILE on success, preserving existing permissions or default umask."
  (mkdir-p (dirname file))
  (let* ((mode (if (file-exists? file)
                   (stat:perms (stat file))
                   (logand #o666 (lognot (umask)))))
         (port (mkstemp (string-append file ".XXXXXX")))
         (temporary (port-filename port)))
    (close-port port)
    (dynamic-wind
      (lambda () #t)
      (lambda ()
        (writer temporary)
        (chmod temporary mode)
        (rename-file temporary file))
      (lambda () (when (file-exists? temporary)
                   (delete-file temporary))))))

(define (fingerprint files values)
  "Hash the named FILES in stable order alongside ordered config VALUES."
  (text-digest
   (object->string
    (cons values (map (lambda (file) (cons file (file-digest file)))
                      (sort files string<?))))))

(define* (nonempty-env name #:optional (fallback #f))
  "Return environment variable NAME when nonempty, otherwise FALLBACK."
  (let ((value (getenv name)))
    (if (and value (not (string-null? value))) value fallback)))

(define (native-tool variable name)
  "Resolve the configured native tool or locate NAME on PATH."
  (or (nonempty-env variable)
      (search-path (string-split (or (getenv "PATH") "") #\:) name)
      (error "Native font tool not found" name)))
