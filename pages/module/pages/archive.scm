(define-module (chinese-fonts-overlay pages archive)
  #:use-module (chinese-fonts-overlay pages util)
  #:use-module (chinese-fonts-overlay pages presentation assets)
  #:use-module (chinese-fonts-overlay pages presentation fonts)
  #:use-module (ice-9 format)
  #:use-module (ice-9 ftw)
  #:use-module (ice-9 popen)
  #:use-module (ice-9 regex)
  #:use-module (rnrs bytevectors)
  #:use-module (rnrs io ports)
  #:use-module (srfi srfi-1)
  #:export (pack-site unpack-site validate-release release-name))

(define maximum-size 1000000000)
(define maximum-files 1000000)

(define sha256-regexp (make-regexp "^[0-9a-f]{64}$"))
(define octal-regexp (make-regexp "^[0-7]+$"))
(define manual-html-regexp (make-regexp "^manual/[A-Za-z0-9_-]+\\.html$"))
(define preview-image-regexp
  (make-regexp "^assets/images/[0-9a-f]{64}\\.webp$"))
(define preview-manifest-regexp
  (make-regexp "^assets/previews/[0-9a-f]{64}\\.json$"))

(define (required-public-paths)
  "Return the required relative filenames for a complete public site."
  (append (browser-assets)
          '("index.html" "catalog.json"
            "manual/index.html" "manual/chinese-fonts-overlay.info")))

(define (require condition message . arguments)
  "Raise MESSAGE with ARGUMENTS when a validation CONDITION is false."
  (unless condition (apply error message arguments)))

(define (matches? pattern value)
  "Match compiled regexp PATTERN against VALUE only when it is a string."
  (and (string? value) (regexp-exec pattern value)))

(define (public-path? name)
  "Recognize a relative regular-file NAME permitted in the public archive."
  (or (matches? preview-image-regexp name)
      (matches? preview-manifest-regexp name)
      (matches? manual-html-regexp name)
      (member name (required-public-paths))
      (member name (commercial-font-names))))

(define (release-name manifest)
  "Return the immutable basename for a validated release MANIFEST."
  (string-append "pages-" (jref manifest "source") "-"
                 (jref manifest "sha256")))

(define (validate-release manifest)
  "Validate the small release manifest before allocating or downloading data."
  (require (and (list? manifest)
                (every (lambda (entry) (and (pair? entry)
                                            (string? (car entry)))) manifest)
                (equal? (sort (map car manifest) string<?)
                        '("files" "schema" "sha256" "size" "source"
                          "unpackedSize")))
           "Invalid release manifest fields")
  (require (and (equal? (jref manifest "schema") 1)
                (valid-revision? (jref manifest "source"))
                (matches? sha256-regexp (jref manifest "sha256")))
           "Invalid release identity")
  (for-each
   (lambda (key)
     (let ((value (jref manifest key)))
       (require (and (exact-integer? value) (< 0 value maximum-size))
                "Invalid release size" key)))
   '("files" "size" "unpackedSize"))
  (let ((files (jref manifest "files")))
    (require (<= (length (required-public-paths)) files maximum-files)
             "Invalid release file count" files maximum-files))
  manifest)

(define (public-files directory)
  "List allowed files in DIRECTORY, rejecting links and incomplete output."
  (define (walk relative)
    (let* ((path (if (string-null? relative) directory
                     (string-append directory "/" relative)))
           (info (lstat path)))
      (case (stat:type info)
        ((regular)
         (require (public-path? relative) "Unexpected public file" relative)
         (list relative))
        ((directory)
         (require (member relative '("" "manual" "assets" "assets/images"
                                     "assets/previews"))
                  "Unexpected public directory" relative)
         (append-map
          (lambda (name)
            (walk (if (string-null? relative) name
                      (string-append relative "/" name))))
          (scandir path (lambda (name) (not (member name '("." "..")))))))
        (else
         (error "Public output contains a link or special file" relative)))))
  (let ((files (sort (walk "") string<?))
        (commercial (commercial-font-names)))
    (require (every (lambda (name) (member name files)) (required-public-paths))
             "Missing required public files")
    (let ((fonts (filter (lambda (name) (member name files)) commercial)))
      (require (or (null? fonts) (equal? fonts commercial))
               "Incomplete commercial interface fonts"))
    files))

(define (size-breakdown directory files)
  "Return (total images previews manual other) byte counts for FILES."
  (let loop ((rest files)
             (total 0)
             (images 0)
             (previews 0)
             (manual 0)
             (other 0))
    (if (null? rest)
        (list total images previews manual other)
        (let* ((file (car rest))
               (bytes (stat:size (stat (string-append directory "/" file)))))
          (cond
           ((string-prefix? "assets/images/" file)
            (loop (cdr rest) (+ total bytes) (+ images bytes)
                  previews manual other))
           ((string-prefix? "assets/previews/" file)
            (loop (cdr rest) (+ total bytes) images
                  (+ previews bytes) manual other))
           ((string-prefix? "manual/" file)
            (loop (cdr rest) (+ total bytes) images
                  previews (+ manual bytes) other))
           (else
            (loop (cdr rest) (+ total bytes) images
                  previews manual (+ other bytes))))))))

(define (pack-site directory source destination)
  "Pack validated public output. DESTINATION must be a new owned directory."
  (require (valid-revision? source) "Invalid source revision")
  (let* ((files (public-files directory))
         (count (length files))
         (sizes (size-breakdown directory files))
         (size (car sizes)))
    (format
     (current-error-port)
     "Archive: ~a files, ~a bytes (images ~a, previews ~a, manual ~a, other ~a)~%"
     count size (list-ref sizes 1) (list-ref sizes 2)
     (list-ref sizes 3) (list-ref sizes 4))
    (require (<= (length (required-public-paths)) count maximum-files)
             "Invalid release file count" count maximum-files)
    (require (< 0 size maximum-size)
             "Website exceeds Pages size limit" size maximum-size)
    (require (equal? source
                     (jref (read-json (string-append directory "/catalog.json"))
                           "sourceRevision"))
             "Catalog source revision differs from release")
    (for-each
     (lambda (asset)
       (let ((expected (nonempty-env (cdr asset)))
             (actual (string-append directory "/" (car asset))))
         (require (and expected
                       (file-exists? expected)
                       (equal? (file-digest expected) (file-digest actual)))
                  "Interface asset differs from its declared input"
                  (car asset))))
     '(("yuyang-regular.ttf" . "UI_FONT_REGULAR")
       ("yuyang-medium.ttf" . "UI_FONT_MEDIUM")
       ("tsanger-license.pdf" . "UI_FONT_LICENSE")))
    (when (any (lambda (name) (member name files)) (commercial-font-names))
      (let ((inputs (commercial-font-inputs (getenv "WEBFONTS_DIR"))))
        (require (pair? inputs) "WEBFONTS_DIR is required to verify webfonts")
        (for-each
         (lambda (entry)
           (require (equal?
                     (file-digest (cdr entry))
                     (file-digest (string-append directory "/" (car entry))))
                    "Interface asset differs from its declared input"
                    (car entry)))
         inputs)))
    (mkdir destination)
    (catch #t
      (lambda ()
        (let ((list-file (string-append destination "/files"))
              (archive (string-append destination "/pages.tar.gz")))
          (write-text list-file (string-append (string-join files "\n") "\n"))
          (run "tar" "--format=ustar" "--mtime=@0" "--owner=0" "--group=0"
               "--numeric-owner" "--mode=0644" "--no-recursion"
               "--hard-dereference" "--force-local"
               "--directory" directory
               "--create" "--gzip" "--file" archive "--files-from" list-file)
          (delete-file list-file)
          (let* ((manifest (validate-release
                            `(("schema" . 1) ("source" . ,source)
                              ("sha256" . ,(file-digest archive))
                              ("size" . ,(stat:size (stat archive)))
                              ("unpackedSize" . ,size)
                              ("files" . ,count))))
                 (base (string-append destination "/" (release-name manifest))))
            (rename-file archive (string-append base ".tar.gz"))
            (write-json (string-append base ".json") manifest)
            manifest)))
      (lambda arguments
        (delete-tree destination)
        (apply throw arguments)))))

(define (header-string bytes start count)
  "Decode a NUL-terminated UTF-8 field within COUNT bytes at byte offset START."
  (let loop ((end start))
    (if (or (= end (+ start count)) (= 0 (bytevector-u8-ref bytes end)))
        (utf8->string (let ((part (make-bytevector (- end start))))
                        (bytevector-copy! bytes start part 0 (- end start))
                        part))
        (loop (+ end 1)))))

(define (octal-field header start count)
  "Read an octal number from COUNT bytes of HEADER at byte offset START."
  (let ((text (string-trim-both (header-string header start count))))
    (require (matches? octal-regexp text) "Invalid tar numeric field")
    (string->number text 8)))

(define (read-exactly port count)
  "Read COUNT bytes from PORT, rejecting premature end of the archive."
  (let ((bytes (get-bytevector-n port count)))
    (require (and (bytevector? bytes) (= (bytevector-length bytes) count))
             "Truncated site archive")
    bytes))

(define (zero-block? bytes)
  "Return true when every byte in the bytevector BYTES is zero."
  (let ((length (bytevector-length bytes)))
    (let loop ((index 0))
      (or (= index length)
          (and (zero? (bytevector-u8-ref bytes index))
               (loop (+ index 1)))))))

(define (header-checksum header)
  "Sum the unsigned bytes of tar HEADER after blanking the checksum field."
  (let loop ((index 0) (total 0))
    (if (= index 512)
        total
        (loop (+ index 1) (+ total (bytevector-u8-ref header index))))))

(define (extract-files port destination manifest)
  "Extract bounded ustar data from PORT into the owned DESTINATION directory."
  ;; Only our regular-file ustar subset is accepted; no links, PAX overrides,
  ;; absolute paths, directories, duplicate entries or executable file modes.
  (let ((seen (make-hash-table))
        (directories (make-hash-table)))
    (let loop ((count 0) (total 0))
      (let ((header (read-exactly port 512)))
        (if (zero-block? header)
            (begin
              (require (and (= total (jref manifest "unpackedSize"))
                            (= count (jref manifest "files"))
                            (every (lambda (name) (hash-ref seen name))
                                   (required-public-paths)))
                       "Site archive contents differ from manifest")
              (require (zero-block? (read-exactly port 512))
                       "Invalid tar end marker")
              ;; Permit record padding, but never drain unbounded output.
              (let ((tail (get-bytevector-n port 10241)))
                (require (or (eof-object? tail)
                             (and (<= (bytevector-length tail) 10240)
                                  (zero-block? tail)))
                         "Unexpected archive trailer")))
            (let* ((name (header-string header 0 100))
                   (size (octal-field header 124 12))
                   (checksum (octal-field header 148 8)))
              (require (and (public-path? name) (not (hash-ref seen name))
                            (equal? (header-string header 257 6) "ustar")
                            (string-null? (header-string header 345 155))
                            (string-null? (header-string header 157 100))
                            (= (bytevector-u8-ref header 156) 48)
                            (= (logand (octal-field header 100 8) #o7111) 0))
                       "Unsafe site archive entry" name)
              (do ((i 148 (+ i 1))) ((= i 156))
                (bytevector-u8-set! header i 32))
              (require (= checksum (header-checksum header))
                       "Invalid tar checksum")
              (require (and (< (+ total size) maximum-size)
                            (<= (+ total size) (jref manifest "unpackedSize"))
                            (< count (jref manifest "files")))
                       "Site archive exceeds declared limits")
              (let* ((path (string-append destination "/" name))
                     (parent (dirname path)))
                (unless (hash-ref directories parent)
                  (mkdir-p parent)
                  (hash-set! directories parent #t))
                (call-with-output-file path
                  (lambda (output)
                    (let copy ((remaining size))
                      (unless (zero? remaining)
                        (let* ((count (min remaining 65536))
                               (bytes (read-exactly port count)))
                          (put-bytevector output bytes)
                          (copy (- remaining count))))))
                  #:binary #t)
                (chmod path #o644))
              (let ((padding (modulo (- size) 512)))
                (unless (zero? padding) (read-exactly port padding)))
              (hash-set! seen name #t)
              (loop (+ count 1) (+ total size))))))))

(define (unpack-site archive manifest destination)
  "Validate and extract into a new directory; remove partial output on error."
  (validate-release manifest)
  (require (and (= (stat:size (lstat archive)) (jref manifest "size"))
                (equal? (file-digest archive) (jref manifest "sha256")))
           "Site archive digest or size mismatch")
  (let ((port #f)
        (created? #f)
        (success? #f))
    (dynamic-wind
        (lambda () #t)
        (lambda ()
          (mkdir destination)
          (set! created? #t)
          (set! port (open-pipe* OPEN_READ "gzip" "--decompress" "--stdout"
                                 "--" archive))
          (extract-files port destination manifest)
          (let* ((pipe port)
                 (status (begin (set! port #f) (close-pipe pipe))))
            (require (zero? status) "Invalid gzip archive"))
          (public-files destination)
          (require (equal? (jref manifest "source")
                           (jref (read-json
                                  (string-append destination "/catalog.json"))
                                 "sourceRevision"))
                   "Catalog source revision differs from release")
          (set! success? #t))
        (lambda ()
          (when port
            (false-if-exception (close-pipe port)))
          (when (and created? (not success?))
            (delete-tree destination))))))
