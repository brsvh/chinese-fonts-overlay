(define-module (chinese-fonts-overlay pages build)
  #:use-module (chinese-fonts-overlay pages util)
  #:use-module (chinese-fonts-overlay pages preview images)
  #:use-module (chinese-fonts-overlay pages preview inspect)
  #:use-module (chinese-fonts-overlay pages preview catalog)
  #:use-module (chinese-fonts-overlay pages preview page)
  #:use-module (chinese-fonts-overlay pages manual navigation)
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

(define (valid-base-url? value)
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

(define hoot-bundle-files
  '("reflect.js" "reflect.wasm" "wtf8.wasm" "main.wasm"))

(define (hashed-filename name digest)
  "Insert the first 16 hex characters of DIGEST before NAME's extension."
  (let ((dot (string-rindex name #\.)))
    (unless (and dot (> dot 0))
      (error "Expected an asset filename with extension" name))
    (string-append (substring name 0 dot)
                   "."
                   (substring digest 0 16)
                   (substring name dot))))

(define (install-browser-assets! output assets-dir)
  "Install favicon in OUTPUT and content-hashed browser assets in ASSETS-DIR."
  (for-each
   (lambda (name)
     (unless (file-exists? (web-file name))
       (error "Missing required browser asset" name)))
   (browser-assets))
  (mkdir-p assets-dir)
  (copy-file (web-file "favicon.svg") (string-append output "/favicon.svg"))
  (let* ((hoot-hash
          (substring
           (text-digest
            (object->string
             (map (lambda (name) (cons name (file-digest (web-file name))))
                  (sort hoot-bundle-files string<?))))
           0 16))
         (hoot-dir (string-append "hoot/" hoot-hash "/"))
         (hoot-target (string-append assets-dir "/" hoot-dir))
         (commercial
          (filter (lambda (name) (file-exists? (web-file name)))
                  (commercial-font-names)))
         (font-files
          (append '("yuyang-regular.ttf" "yuyang-medium.ttf") commercial))
         (other-files
          (remove (lambda (name)
                    (or (member name hoot-bundle-files)
                        (member name font-files)
                        (member name '("favicon.svg" "fonts.css"))))
                  (browser-assets)))
         (install-hashed!
          (lambda (name)
            (let* ((source (web-file name))
                   (hashed (hashed-filename name (file-digest source))))
              (copy-file source (string-append assets-dir "/" hashed))
              (cons name hashed)))))
    (unless (or (null? commercial)
                (= (length commercial) (length (commercial-font-names))))
      (error "Incomplete commercial interface webfonts"
             (lset-difference equal? (commercial-font-names) commercial)))
    (mkdir-p hoot-target)
    (for-each
     (lambda (name)
       (copy-file (web-file name) (string-append hoot-target name)))
     hoot-bundle-files)
    (let* ((font-entries (map install-hashed! font-files))
           (other-entries (map install-hashed! other-files))
           (fonts-css
            (fonts-stylesheet (not (null? commercial))
                              (lambda (name) (cdr (assoc name font-entries)))))
           (fonts-css-name (hashed-filename "fonts.css" (text-digest fonts-css))))
      (write-text (string-append assets-dir "/" fonts-css-name) fonts-css)
      (append (list (cons "hoot-dir" hoot-dir)
                    (cons "fonts.css" fonts-css-name))
              font-entries
              other-entries))))

(define (assemble-site! catalog preview-dir manual output assets-dir revision
                        image-base-url assets-base-url)
  "Assemble the prepared previews, manual and hashed assets into OUTPUT and ASSETS-DIR."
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
  (let* ((assets (install-browser-assets! output assets-dir))
         (preview-assets-prefix
          (if (string-null? assets-base-url) "assets/" assets-base-url))
         (manual-assets-prefix
          (if (string-null? assets-base-url) "../assets/" assets-base-url))
         (manual-links (manual-package-links manual))
         (rendered (load-preview-records catalog preview-dir))
         (indexed
          (index-package-details! catalog rendered assets-dir
                                  preview-assets-prefix revision))
         (image-base
          (if (string-null? image-base-url) "assets/images/" image-base-url)))
    (write-preview-page! indexed output image-base preview-assets-prefix
                         assets manual-links)
    (install-manual manual output revision manual-assets-prefix assets)))

(define (file-state file)
  "Describe FILE's identity, size and modification state without reading it."
  (let ((info (stat file)))
    (list file (stat:ino info) (stat:size info)
          (stat:mtime info) (stat:mtimensec info)
          (stat:ctime info) (stat:ctimensec info))))

(define (output-digest digest directories)
  "Combine the input DIGEST with the state of every file in DIRECTORIES."
  (text-digest
   (object->string
    (cons digest
          (map file-state (append-map files-under directories))))))

(define (current? stamp digest directories)
  "Check that STAMP matches DIGEST and every directory in DIRECTORIES is unchanged."
  (and (file-exists? stamp)
       (every file-exists? directories)
       (string=? (output-digest digest directories) (read-text stamp))))

(define (record! stamp digest directories)
  "Record DIGEST and the complete published DIRECTORIES trees."
  (let ((value (output-digest digest directories)))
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

(define (replace-two-directories! first second populate!)
  "Populate and install FIRST and SECOND together, rolling back both on error."
  (define (checked-target path)
    (let ((target (and (string? path) (string-trim-right path #\/))))
      (when (or (not target)
                (string-null? target)
                (member (basename target) '("." ".." "/")))
        (error "Invalid output directory" path))
      (let ((existing (false-if-exception (lstat target))))
        (when (and existing (not (eq? 'directory (stat:type existing))))
          (error "Output path is not a directory" target)))
      target))
  (let* ((first-target (checked-target first))
         (second-target (checked-target second))
         (temporary (temporary-directory (dirname first-target)))
         (first-staging (string-append temporary "/first-new"))
         (second-staging (string-append temporary "/second-new"))
         (first-backup (string-append temporary "/first-previous"))
         (second-backup (string-append temporary "/second-previous"))
         (first-installed? #f)
         (second-installed? #f)
         (installed? #f))
    (define (restore! target staging backup moved?)
      (when moved?
        (when (false-if-exception (lstat target))
          (rename-file target staging)))
      (when (false-if-exception (lstat backup))
        (rename-file backup target)))
    (dynamic-wind
      (lambda () #t)
      (lambda ()
        (mkdir first-staging)
        (mkdir second-staging)
        (populate! first-staging second-staging)
        (catch 'system-error
          (lambda ()
            (when (false-if-exception (lstat first-target))
              (rename-file first-target first-backup))
            (when (false-if-exception (lstat second-target))
              (rename-file second-target second-backup))
            (rename-file first-staging first-target)
            (set! first-installed? #t)
            (rename-file second-staging second-target)
            (set! second-installed? #t)
            (set! installed? #t))
          (lambda args
            (restore! second-target second-staging second-backup
                      second-installed?)
            (restore! first-target first-staging first-backup
                      first-installed?)
            (apply throw args))))
      (lambda ()
        (if (and (not installed?)
                 (or (false-if-exception (lstat first-backup))
                     (false-if-exception (lstat second-backup))))
            (format (current-error-port)
                    "Previous outputs retained under ~a~%" temporary)
            (delete-tree temporary))))))

(define* (build-site root directory cache catalog-file fonts-file
                     revision manual
                     #:optional (image-base-url "") (preview-state "")
                     (assets-base-url ""))
  "Build DIRECTORY/public from declared inputs, reusing unchanged stages."
  (unless (valid-revision? revision)
    (error "Expected a full source commit SHA" revision))
  (unless (valid-base-url? image-base-url)
    (error "Expected an HTTPS image base URL ending with '/'" image-base-url))
  (unless (valid-base-url? assets-base-url)
    (error "Expected an HTTPS assets base URL ending with '/'" assets-base-url))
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
         (external-assets? (not (string-null? assets-base-url)))
         (output (string-append directory "/public"))
         (assets-output (string-append directory "/assets"))
         (tracked-outputs
          (if external-assets? (list output assets-output) (list output)))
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
                (unless (current? preview-stamp digest (list preview-dir))
                  (replace-directory! preview-dir
                    (lambda (staging)
                      (prepare-previews catalog fonts cache staging preview-dir
                                        inspection)))
                  (record! preview-stamp digest (list preview-dir)))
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
           (list revision preview-digest image-base-url assets-base-url))))
    (if (current? stamp digest tracked-outputs)
        (format #t "Website is up to date: ~a~%" output)
        (begin
          (if external-assets?
              (replace-two-directories! assets-output output
                (lambda (assets-staging public-staging)
                  (assemble-site! catalog preview-dir manual
                                  public-staging assets-staging
                                  revision image-base-url
                                  assets-base-url)))
              (begin
                (replace-directory! output
                  (lambda (public-staging)
                    (assemble-site! catalog preview-dir manual
                                    public-staging
                                    (string-append public-staging "/assets")
                                    revision image-base-url
                                    assets-base-url)))
                (delete-tree assets-output)))
          (record! stamp digest tracked-outputs)
          (format #t "Built website: ~a~%" output)))))
