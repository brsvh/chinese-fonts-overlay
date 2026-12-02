(define-module (chinese-fonts-overlay pages build)
  #:use-module (chinese-fonts-overlay pages util)
  #:use-module (chinese-fonts-overlay pages preview images)
  #:use-module (chinese-fonts-overlay pages preview inspect)
  #:use-module (chinese-fonts-overlay pages preview catalog)
  #:use-module (chinese-fonts-overlay pages preview page)
  #:use-module (chinese-fonts-overlay pages manual page)
  #:use-module (chinese-fonts-overlay pages presentation assets)
  #:use-module (chinese-fonts-overlay pages presentation fonts)
  #:use-module (chinese-fonts-overlay pages presentation layout)
  #:use-module (ice-9 regex)
  #:use-module (srfi srfi-1)
  #:use-module (web uri)
  #:export (build-site))

(define host-label-regexp
  (make-regexp "^[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?$"))

(define path-segment-regexp
  (make-regexp "^[A-Za-z0-9._~-]+$"))

(define (valid-hostname? host)
  "Check whether HOST is a syntactically valid DNS hostname."
  (and (string? host)
       (not (string-index host #\nul))
       (> (string-length host) 0)
       (<= (string-length host) 253)
       (let ((labels (string-split host #\.)))
         (and (every (lambda (label)
                       (if (regexp-exec host-label-regexp label) #t #f))
                     labels)
              (not (string-every
                    (lambda (ch) (and (char>=? ch #\0) (char<=? ch #\9)))
                    (last labels)))))))

(define (valid-base-path? path)
  "Check whether PATH begins and ends with '/' without empty or dot segments."
  (and (string? path)
       (not (string-index path #\nul))
       (string-prefix? "/" path)
       (string-suffix? "/" path)
       (or (string=? path "/")
           (let ((inner (substring path 1 (- (string-length path) 1))))
             (every (lambda (segment)
                      (and (not (member segment '("." "..")))
                           (if (regexp-exec path-segment-regexp segment)
                               #t #f)))
                    (string-split inner #\/))))))

(define (valid-image-base-url? value)
  "Accept empty local mode or an explicit HTTPS URL ending in a slash."
  (and (string? value)
       (or (string-null? value)
           (let* ((uri (string->uri value))
                  (port (and uri (uri-port uri))))
             (and uri
                  (eq? (uri-scheme uri) 'https)
                  (not (uri-userinfo uri))
                  (not (uri-query uri))
                  (not (uri-fragment uri))
                  (valid-hostname? (uri-host uri))
                  (or (not port)
                      (and (exact-integer? port) (<= 1 port 65535)))
                  (valid-base-path? (uri-path uri))
                  (string=?
                   value
                   (string-append "https://"
                                  (uri-host uri)
                                  (if port
                                      (string-append ":" (number->string port))
                                      "")
                                  (uri-path uri))))))))

(define (assemble-site! catalog preview-dir manual output revision
                        image-base-url)
  "Assemble the prepared previews, manual and browser assets in OUTPUT."
  (when (string-null? image-base-url)
    (let ((images (string-append preview-dir "/images")))
      (for-each
       (lambda (file)
         (let ((target
                (string-append output "/assets"
                               (substring file (string-length preview-dir)))))
           (mkdir-p (dirname target))
           (copy-file file target)))
       (files-under images))))
  (let* ((rendered (load-preview-records catalog preview-dir))
         (indexed (index-preview-manifests! catalog rendered output revision))
         (image-base
          (if (string-null? image-base-url) "assets/images/" image-base-url)))
    (write-preview-page! indexed output image-base))
  (install-manual manual output revision)
  (for-each
   (lambda (name)
     (let ((source (web-file name)))
       (unless (file-exists? source)
         (error "Missing required browser asset" name))
       (copy-file source (string-append output "/" name))))
   (append (browser-assets)
           (filter (lambda (name) (file-exists? (web-file name)))
                   (commercial-font-names)))))

(define (file-state file)
  "Describe FILE's identity, size and modification state without reading it."
  (let ((info (stat file)))
    (list file (stat:ino info) (stat:size info)
          (stat:mtime info) (stat:mtimensec info)
          (stat:ctime info) (stat:ctimensec info))))

(define (output-digest digest directory)
  "Combine the input DIGEST with the state of every file in DIRECTORY."
  (text-digest
   (object->string (cons digest (map file-state (files-under directory))))))

(define (current? stamp digest output)
  "Check that STAMP matches DIGEST and the complete OUTPUT tree is unchanged."
  (and (file-exists? stamp) (file-exists? output)
       (string=? (output-digest digest output) (read-text stamp))))

(define (record! stamp digest output)
  "Record DIGEST and the complete published OUTPUT tree."
  (let ((value (output-digest digest output)))
    (atomic-write stamp (lambda (file) (write-text file value)))))

(define (font-input-state inputs)
  "Track immutable store paths, or file changes in explicit local font inputs."
  (map
   (lambda (entry)
     (unless (and (equal? (map car (cdr entry)) '("renderPath"))
                  (string? (jref (cdr entry) "renderPath")))
       (error "Font must only have a local renderer path" (car entry)))
     (let ((path (canonicalize-path (jref (cdr entry) "renderPath"))))
       (cons (car entry)
             (if (string-prefix? "/nix/store/" path) path
                 (map file-state (filter font-file? (files-under path)))))))
   inputs))

(define (preview-state-digest catalog directory)
  "Hash every per-package preview record file required by CATALOG in DIRECTORY."
  (let ((info (and (string? directory)
                   (not (string-null? directory))
                   (false-if-exception (stat directory)))))
    (unless (and info (eq? 'directory (stat:type info)))
      (error "Missing preview state directory" directory)))
  (let ((files
         (map (lambda (package)
                (preview-record-file directory (jref package "id")))
              (jarray (jref catalog "packages")))))
    (fingerprint files '())))

(define* (build-site root directory cache catalog-file fonts-file
                     revision manual
                     #:optional (image-base-url "") (preview-state ""))
  "Build DIRECTORY/public from declared inputs, reusing unchanged stages."
  (unless (valid-revision? revision)
    (error "Expected a full source commit SHA" revision))
  (unless (valid-image-base-url? image-base-url)
    (error "Expected an HTTPS image base URL ending with '/'" image-base-url))
  (if (not (string-null? preview-state))
      (begin
        (when (string-null? image-base-url)
          (error "External IMAGE_BASE_URL is required with PREVIEW_STATE"))
        (unless (string-null? fonts-file)
          (error "FONT_INPUTS cannot be combined with PREVIEW_STATE")))
      (when (string-null? fonts-file)
        (error "FONT_INPUTS is required without PREVIEW_STATE")))
  (let* ((catalog (read-json catalog-file))
         (web (or (nonempty-env "FONT_PAGES_WEB")
                  (error "FONT_PAGES_WEB is not set")))
         (output (string-append directory "/public"))
         (stamp (string-append directory "/public.sha256"))
         (module-root (string-append root "/module/pages/"))
         (preview-dir
          (if (string-null? preview-state)
              (string-append directory "/previews")
              preview-state))
         (preview-digest
          (if (not (string-null? preview-state))
              (preview-state-digest catalog preview-state)
              (let* ((fonts (read-json fonts-file))
                     (renderer
                      (native-tool "FONT_PAGES_RENDERER"
                                   "render-font-samples"))
                     (preview-stamp
                      (string-append directory "/previews.sha256"))
                     (inspection (inspection-revision))
                     (digest
                      (fingerprint
                       (list (in-vicinity module-root "preview/images.scm")
                             renderer)
                       (list inspection
                             (map (lambda (package)
                                    (list (jref package "id")
                                          (jref package "languages")))
                                  (jarray (jref catalog "packages")))
                             (font-input-state fonts)
                             (capture renderer "--encoder-version")))))
                (unless (current? preview-stamp digest preview-dir)
                  (replace-directory! preview-dir
                    (lambda (staging)
                      (prepare-previews catalog fonts cache staging preview-dir
                                        inspection)))
                  (record! preview-stamp digest preview-dir))
                (read-text preview-stamp))))
         (digest
          (fingerprint
           (append (list catalog-file
                         (string-append module-root "build.scm")
                         (string-append module-root "util.scm")
                         (string-append module-root "preview/catalog.scm")
                         (string-append module-root "preview/page.scm")
                         (string-append module-root "preview/samples.scm")
                         (string-append module-root "presentation/assets.scm")
                         (string-append module-root "presentation/layout.scm")
                         (string-append module-root "presentation/fonts.scm")
                         (string-append module-root "manual/navigation.scm")
                         (string-append module-root "manual/page.scm")
                         (string-append module-root "manual/validation.scm")
                         (string-append root "/build-aux/build.scm"))
                   (files-under (string-append root "/etc"))
                   (files-under manual)
                   (files-under web))
           (list revision preview-digest image-base-url))))
    (if (current? stamp digest output)
        (format #t "Website is up to date: ~a~%" output)
        (begin
          (replace-directory! output
            (lambda (staging)
              (assemble-site! catalog preview-dir manual staging
                              revision image-base-url)))
          (record! stamp digest output)
          (format #t "Built website: ~a~%" output)))))
