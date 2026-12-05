(use-modules (chinese-fonts-overlay pages util)
             (chinese-fonts-overlay pages build)
             (chinese-fonts-overlay pages presentation assets)
             (chinese-fonts-overlay pages presentation fonts)
             (chinese-fonts-overlay pages presentation layout)
             (chinese-fonts-overlay pages preview images)
             (chinese-fonts-overlay pages preview inspect)
             (srfi srfi-1)
             (srfi srfi-64))

;; Static publication must preserve Unicode labels in minimal environments.
(setlocale LC_ALL "C")

(test-begin "publication")
(define runner (test-runner-current))
(define fixtures (getenv "FONT_PAGES_FIXTURES"))
(define source-root (getenv "FONT_PAGES_SOURCE"))
(define temporary (temporary-directory (nonempty-env "TMPDIR" "/tmp")))

(define (with-env name value thunk)
  "Run THUNK with NAME set to VALUE, restoring its prior environment state."
  (let ((previous (getenv name)))
    (dynamic-wind
      (lambda () (setenv name value))
      thunk
      (lambda ()
        (if previous
            (setenv name previous)
            (unsetenv name))))))

(define (command-result thunk)
  "Run THUNK and return its exit status paired with captured diagnostics."
  (let* ((file (string-append temporary "/diagnostic"))
         (status (call-with-output-file
                     file
                   (lambda (port)
                     (set-port-encoding! port "UTF-8")
                     (with-error-to-port port thunk)))))
    (cons status (read-text file))))

(dynamic-wind
  (lambda () #t)
  (lambda ()
    (let* ((source (string-append temporary "/project/pages"))
           (modules (string-append source "/module"))
           (handwritten (in-vicinity modules "pages/manual/reference.scm"))
           (alias (string-append temporary "/linked-modules"))
           (cli (string-append source-root "/build-aux/directories.scm")))
      (define (rejected? args)
        (let ((result
               (command-result
                (lambda ()
                  (apply system* (nonempty-env "GUILE" "guile")
                         "--no-auto-compile" "-L"
                         (string-append source-root "/module")
                         cli args)))))
          (and (eqv? 1 (status:exit-val (car result)))
               (string-contains (cdr result)
                                "Output directory overlaps the source tree"))))
      (mkdir-p (dirname handwritten))
      (write-text handwritten "source")
      (symlink modules alias)
      (test-assert
        "Building and cleaning reject source directories through symlinks"
        (and (every rejected?
                    (list (list "clean-build" source
                                (in-vicinity modules "pages"))
                          (list "clean-cache" source alias)
                          (list "check" source (string-append alias "/new"))))
             (equal? (read-text handwritten) "source"))))

    (let* ((directory (string-append temporary "/previous"))
           (file (string-append directory "/page")))
      (mkdir directory)
      (write-text file "previous")
      (test-assert "Failed installation restores the previous directory"
        (and (catch 'system-error
               (lambda () (replace-directory! directory rmdir) #f)
               (lambda args #t))
             (equal? (read-text file) "previous"))))

    (let ((image-pixels
           (call-with-input-string
            (capture (getenv "FONT_PAGES_IMAGE_FIXTURES") temporary) read)))
      (test-equal
        "Lossless WebP preserves straight RGBA from padded Cairo pixels"
        (car image-pixels) (cadr image-pixels)))

    (let* ((library (string-append temporary "/webfonts-library"))
           (web-copy (string-append temporary "/webfonts-out"))
           (inputs (commercial-font-inputs library)))
      (for-each (lambda (entry)
                  (mkdir-p (dirname (cdr entry)))
                  (write-text (cdr entry) (car entry)))
                inputs)
      (prepare-interface library web-copy)
      (let ((css (read-text (string-append web-copy "/fonts.css"))))
        (test-assert "Commercial webfonts install original bytes and CSS"
          (and (every (lambda (entry)
                        (equal?
                         (file-digest (cdr entry))
                         (file-digest
                          (string-append web-copy "/" (car entry)))))
                      inputs)
               (string-contains css "woff2")
               (string-contains css "--site-code-font: Triplicate"))))
      (prepare-interface #f web-copy)
      (let ((css (read-text (string-append web-copy "/fonts.css"))))
        (test-assert "Clearing WEBFONTS_DIR removes commercial fonts and CSS"
          (and (not (any (lambda (name)
                           (file-exists? (string-append web-copy "/" name)))
                         (commercial-font-names)))
               (not (string-contains css "woff2"))
               (not (string-contains css "--site-code-font"))
               (string-contains css "yuyang-regular.ttf")))))

    (let* ((output (string-append temporary "/public"))
           (revision "0123456789012345678901234567890123456789")
           (fixture-package
            (lambda (name font languages)
              (let ((directory
                     (string-append temporary "/" name "/share/fonts")))
                (mkdir-p directory)
                (copy-file (string-append fixtures "/" font)
                           (string-append directory "/" font)))
              `(("id" . ,(string-append "test." name))
                ("pname" . ,name)
                ("displayName" . ,(string-append "测试字体 " name ": @{A}, B"))
                ("attribute" . ,(string-append "testPackages." name))
                ("version" . "1")
                ("vendor" . "test")
                ("vendorName" . "测试字库")
                ("description" . "<script>unsafe</script>")
                ("longDescription" . "详细说明，\n支持多行中文")
                ("languages" . ,languages)
                ("styles" . #("sans"))
                ("embedding" . #t)
                ("licenseCost" . "free")
                ("licenses"
                 . #((("id" . "CC0-1.0") ("name" . "CC0") ("free" . #t)
                      ("spdxId" . "CC0-1.0")
                      ("url" . "https://example.test/license"))))
                ("redistributable" . #f)
                ("homepages"
                 . ,(cond
                     ((string=? name "english")
                      #("javascript:alert(1)"
                        "https://example.test/font?lang=en&view=family"
                        "https://example.test/font/source"))
                     ((string=? name "variable")
                      #("https://example.test/variable"))
                     (else #("javascript:alert(1)"))))
                ("source"
                 ("path" . ,(string-append "packages/test/"
                                           name "/package.nix")))
                ("notices"
                 . #((("level" . "warning") ("text" . "<unsafe>\n正文说明")))))))
           (packages
            (list (fixture-package "english" "english.ttf" #("en" "zh-cn"))
                  (fixture-package "missing" "english.ttf" #("ja"))
                  (fixture-package "symbols" "symbols.ttf" #())
                  (fixture-package "variable" "variable.ttf" #("en"))
                  (fixture-package "collection" "collection.ttc" #("en"))))
           (catalog
            `(("packages" . ,(list->vector packages))
              ("vendors" ("test" . "Fixture（测试字库）"))
              ("licenseCostLabels" ("free" . "无许可费")
               ("gratisCommercialUse" . "商业免费许可")
               ("gratisPersonalUse" . "个人免费许可") ("paid" . "付费使用"))
              ("styleLabels" ("sans" . "无衬线体"))
              ("noticeLevelLabels" ("warning" . "警告"))))
           (manual-build (string-append temporary "/docs"))
           (manual (string-append manual-build "/manual"))
           (manual-reference (string-append temporary "/reference.json"))
           (inputs
            (map (lambda (package)
                   (cons (jref package "id")
                         `(("renderPath"
                            . ,(string-append temporary "/"
                                              (jref package "pname"))))))
                 packages)))
      (define* (build-result metadata sources
                             #:optional (commit revision) (image-base-url "")
                             (preview-state "") (target-dir temporary)
                             (assets-base-url ""))
        (let ((catalog-file (string-append temporary "/catalog.json"))
              (inputs-file (string-append temporary "/inputs.json")))
          (write-json catalog-file metadata)
          (when sources (write-json inputs-file sources))
          (command-result
           (lambda ()
             (catch #t
               (lambda ()
                 (build-site source-root target-dir
                             (string-append temporary "/cache")
                             catalog-file (if sources inputs-file "")
                             commit manual image-base-url preview-state
                             assets-base-url)
                 0)
               (lambda (key . args)
                 (print-exception (current-error-port) #f key args)
                 1))))))
      (define (published-files)
        (map (lambda (file)
               (cons (substring file (+ 1 (string-length output)))
                     (file-digest file)))
             (sort (files-under output) string<?)))
      (write-json manual-reference catalog)
      (run "env" "-u" "MAKEFLAGS" "-u" "MANUAL" "make" "-C" source-root
           "check-manual"
           (string-append "BUILD_DIR=" manual-build)
           (string-append "REFERENCE=" manual-reference)
           (string-append "SOURCE_REVISION=" revision))
      (mkdir-p (string-append output "/assets/fonts"))
      (write-text (string-append output "/assets/fonts/stale.ttf") "stale font")
      (test-assert "Build complete static site"
        (let ((result (build-result catalog inputs)))
          (unless (zero? (car result))
            (display (cdr result) (current-error-port)))
          (zero? (car result))))
      (let* ((page (read-text (string-append output "/index.html")))
             (preview-record
              (lambda (name)
                (read-json
                 (string-append temporary "/previews/"
                                (package-preview-path
                                 (string-append "test." name))))))
             (published-faces
              (lambda (name)
                (jarray (jref (preview-record name) "faces"))))
             (published-samples
              (lambda (name)
                (jref (car (published-faces name)) "samples")))
             (snapshot (published-files)))
        (test-assert
          "Readable metadata is preserved and escaped; unsafe links are omitted"
          (and (string-contains page "&lt;script&gt;unsafe&lt;/script&gt;")
               (string-contains page "&lt;unsafe&gt;\n正文说明")
               (string-contains page "class=\"face-names\"")
               (string-contains page "manual/Vendor_002dtest.html#")
               (not (string-contains page "class=\"face-item\""))
               (not (string-contains page "class=\"package-metadata\""))
               (not (string-contains page "javascript:"))
               (not (string-contains page temporary))))
        (test-assert "Package and site links use the source revision"
          (every (lambda (fragment) (string-contains page fragment))
                 (list (string-append "/tree/" revision)
                       (string-append revision
                                      "/packages/test/english/package.nix")
                       (string-append revision "/COPYING"))))
        (test-assert
          "Manual shares the site shell and preserves literal metadata"
          (let ((manual-page
                 (read-text
                  (string-append output "/manual/Vendor_002dtest.html"))))
            (and (string-contains page "href=\"./manual/index.html\"")
                 (string-contains manual-page "aria-label=\"手册目录\"")
                 (string-contains manual-page (string-append "/tree/" revision))
                 (string-contains manual-page
                                  "&lt;script&gt;unsafe&lt;/script&gt;")
                 (not (string-contains manual-page "href=\"javascript:"))
                 (file-exists?
                  (string-append output
                                 "/manual/chinese-fonts-overlay.info")))))
        (test-assert
          "Manual HTML collapses CJK breaks while preserving code and Latin"
          (let ((manual-index
                 (read-text (string-append output "/manual/index.html")))
                (manual-vendor
                 (read-text
                  (string-append output "/manual/Vendor_002dtest.html")))
                (manual-installation
                 (read-text
                  (string-append output "/manual/Installation.html")))
                (manual-attributes
                 (read-text
                  (string-append output "/manual/Package_002dAttributes.html")))
                (manual-nixos
                 (read-text (string-append output "/manual/NixOS.html"))))
            (and (string-contains manual-index "由于同步收录发行方")
                 (not (string-contains manual-index "由于同步收录\n发行方"))
                 (string-contains manual-vendor "详细说明，支持多行中文")
                 (string-contains manual-installation "启用\noverlay")
                 (string-contains manual-attributes "而\n마루 부리")
                 (string-contains manual-nixos
                                  "chinese-fonts-overlay = {\n  url ="))))
        (test-assert
          "Both entry points include the MB Type and Tsanger font licenses"
          (let ((chapter
                 (read-text
                  (string-append output "/manual/Installation.html"))))
            (and (every
                  (lambda (html)
                    (and (string-contains html "commandfor=\"site-notices\"")
                         (string-contains html "<dialog")
                         (string-contains
                          html "href=\"https://mbtype.com/license/\"")
                         (string-contains
                          html
                          "https://protesilaos.com/emacs/modus-themes-colors")))
                  (list page chapter))
                 (string-contains page "href=\"assets/tsanger-license.")
                 (string-contains chapter "href=\"../assets/tsanger-license."))))
        (test-assert
          "Single and multiple upstream homepages are linked in source order"
          (let ((first
                 (string-contains
                  page
                  "href=\"https://example.test/font?lang=en&amp;view=family\""))
                (second
                 (string-contains
                  page "href=\"https://example.test/font/source\"")))
            (and first second (< first second)
                 (string-contains
                  page "href=\"https://example.test/variable\""))))
        (test-equal "Previews respect covered, missing and unknown languages"
          '(("en") () ("unknown"))
          (map (lambda (name) (map car (published-samples name)))
               '("english" "missing" "symbols")))
        (test-equal "Every named weight and collection member is published"
          '(("Variable Light" "Variable Regular" "Variable Bold")
            ("First Regular" "Second Regular"))
          (map (lambda (name)
                 (map (lambda (face) (jref face "name"))
                      (published-faces name)))
               '("variable" "collection")))
        (test-assert
          "HTML and per-package JSON preserve metadata and compact manifests"
          (let* ((face (car (published-faces "variable")))
                 (pkg-files
                  (files-under (string-append output "/assets/packages")))
                 (pkg-records (map read-json pkg-files)))
            (and (string-contains
                  page "data-name=\"测试字体 english: @{A}, B\"")
                 (string-contains page "data-embedding=\"true\"")
                 (string-contains page "data-license=\"open\"")
                 (string-contains page "data-rendered-lang=\"en\"")
                 (string-contains page "data-package-url=\"assets/packages/")
                 (string-contains page "再分发受限")
                 (= 300 (jref face "weight"))
                 (equal? "normal" (jref face "style"))
                 (= (length packages) (length pkg-files))
                 (any (lambda (record)
                        (string-contains
                         (jref (jref record "info") "long" "")
                         "详细说明"))
                      pkg-records))))
        (test-assert
          "Static output includes only hashed interface fonts and assets"
          (let* ((names (map car snapshot))
                 (has-prefix?
                  (lambda (prefix suffix)
                    (any (lambda (name)
                           (and (string-prefix? prefix name)
                                (string-suffix? suffix name)))
                         names)))
                 (ttf-files (filter font-file? names))
                 (woff2-files
                  (filter (lambda (name) (string-suffix? ".woff2" name)) names))
                 (expected-commercial
                  (filter (lambda (name) (file-exists? (web-file name)))
                          (commercial-font-names))))
            (and (assoc "index.html" snapshot)
                 (assoc "favicon.svg" snapshot)
                 (has-prefix? "assets/style." ".css")
                 (has-prefix? "assets/fonts." ".css")
                 (has-prefix? "assets/navigation." ".js")
                 (has-prefix? "assets/bridge." ".js")
                 (has-prefix? "assets/presentation." ".js")
                 (has-prefix? "assets/cc0." ".svg")
                 (has-prefix? "assets/tsanger-license." ".pdf")
                 (has-prefix? "assets/hoot/" "/main.wasm")
                 (has-prefix? "assets/hoot/" "/reflect.js")
                 (has-prefix? "assets/hoot/" "/reflect.wasm")
                 (has-prefix? "assets/hoot/" "/wtf8.wasm")
                 (not (assoc "catalog.json" snapshot))
                 (not (assoc "previews.json" snapshot))
                 (not (assoc "notices-dialog.html" snapshot))
                 (not (assoc "startup-head.html" snapshot))
                 (string-contains
                  page
                  (string-append "id=\"sample-texts\" type=\"application/json\" "
                                 "data-image-base=\"assets/images/\""))
                 (= 2 (length ttf-files))
                 (has-prefix? "assets/yuyang-regular." ".ttf")
                 (has-prefix? "assets/yuyang-medium." ".ttf")
                 (= (length expected-commercial) (length woff2-files))
                 (let ((images
                        (files-under (string-append output "/assets/images"))))
                   (and (pair? images)
                        (every (lambda (file)
                                 (and (string-suffix? ".webp" file)
                                      (validate-image file)))
                               images))))))
        (let ((style
               (find (lambda (file)
                       (and (string-contains file "/assets/style.")
                            (string-suffix? ".css" file)))
                     (files-under output))))
          (define (rebuild)
            (system* (nonempty-env "GUILE" "guile") "--no-auto-compile"
                     "-L" (string-append source-root "/module")
                     (string-append source-root "/build-aux/build.scm")
                     source-root temporary (string-append temporary "/cache")
                     (string-append temporary "/catalog.json")
                     (string-append temporary "/inputs.json") revision manual))
          (test-assert "Incremental builds restore changed and missing output"
            (and style
                 (zero? (rebuild))
                 (let ((image
                        (car (files-under
                              (string-append temporary "/previews/images")))))
                   (delete-file style)
                   (write-text
                    (string-append
                     output "/assets/images/"
                     (vector-ref (cdar (published-samples "english")) 0)
                     ".webp")
                    "damaged published image")
                   (write-text image "damaged prepared preview")
                   (write-text
                    (string-append temporary "/previews/"
                                   (package-preview-path "test.english"))
                    "damaged preview record")
                   (and (zero? (rebuild))
                        (equal? snapshot (published-files))
                        (validate-image image))))))
        (for-each
         (lambda (case)
           (let ((result (build-result (car case) (cadr case) (caddr case))))
             (test-assert (cadddr case)
               (and (= 1 (car result))
                    (string-contains (cdr result) (cadddr case))))))
         (list
          (list catalog (cdr inputs) revision
                "Preview selection must match the complete catalog")
          (list catalog
                (jset inputs "test.english"
                      '(("path" . "font.ttf") ("renderPath" . #f)))
                revision "Font must only have a local renderer path")
          (list (jset catalog "packages"
                      (list->vector
                       (cons (jset (car packages) "languages" #("xx"))
                             (cdr packages))))
                inputs revision "Missing language samples")
          (list catalog inputs "main" "Expected a full source commit SHA")))
        (let* ((file (string-append manual "/reference.json"))
               (reference (read-json file)))
          (dynamic-wind
            (lambda ()
              (write-json file
                          (jset reference "sourceRevision"
                                (make-string 40 #\a))))
            (lambda ()
              (let ((result (build-result catalog inputs)))
                (test-assert "Reject a manual from a different source revision"
                  (and (= 1 (car result))
                       (string-contains
                        (cdr result)
                        "Manual and website source revisions differ")))))
            (lambda () (write-json file reference))))
        (let ((page (string-append manual "/html/Installation.html"))
              (saved (string-append temporary "/saved-manual-page")))
          (dynamic-wind
            (lambda () (rename-file page saved))
            (lambda ()
              (let ((result (build-result catalog inputs)))
                (test-assert "Reject a manual with a missing linked page"
                  (and (= 1 (car result))
                       (string-contains (cdr result) "Broken manual link")))))
            (lambda () (rename-file saved page))))
        (let ((alt-web (string-append temporary "/alt-web"))
              (alt-build (string-append temporary "/alt-build")))
          (mkdir-p alt-web)
          (for-each
           (lambda (file)
             (copy-file file (string-append alt-web "/" (basename file))))
           (files-under (getenv "FONT_PAGES_WEB")))
          (with-env
           "FONT_PAGES_WEB" alt-web
           (lambda ()
             (let* ((res (build-result catalog inputs revision "" "" alt-build))
                    (hoot-entry
                     (lambda (dir)
                       (find (lambda (file) (string-suffix? "/main.wasm" file))
                             (files-under dir))))
                    (first (hoot-entry output))
                    (second (hoot-entry (string-append alt-build "/public"))))
               (test-assert
                 "Hoot bundle hash depends only on bytes, not FONT_PAGES_WEB path"
                 (and (zero? (car res))
                      first second
                      (equal? (substring first (+ 1 (string-length output)))
                              (substring second
                                         (+ 1 (string-length
                                               (string-append alt-build
                                                              "/public")))))))))))
        (let ((incomplete-web (string-append temporary "/incomplete-web")))
          (mkdir-p incomplete-web)
          (for-each
           (lambda (file)
             (unless (equal? (basename file) "bridge.js")
               (copy-file file
                          (string-append incomplete-web "/" (basename file)))))
           (files-under (getenv "FONT_PAGES_WEB")))
          (with-env
           "FONT_PAGES_WEB" incomplete-web
           (lambda ()
             (let ((result (build-result catalog inputs)))
               (test-assert "Missing browser assets abort publication"
                 (and (= 1 (car result))
                      (string-contains (cdr result)
                                       "Missing required browser asset")))))))
        (let ((empty-renderer
               (search-path (string-split (getenv "PATH") #\:) "true")))
          (with-env
           "FONT_PAGES_RENDERER" empty-renderer
           (lambda ()
             (let ((result (build-result catalog inputs)))
               (test-assert "Changed renderer invalidates cached images"
                 (and (= 1 (car result))
                      (string-contains (cdr result)
                                       "Renderer produced no result")))))))
        (let ((failed-inspector
               (search-path (string-split (getenv "PATH") #\:) "false")))
          (with-env
           "FONT_PAGES_INSPECTOR" failed-inspector
           (lambda ()
             (let ((result (build-result catalog inputs)))
               (test-assert "Changed inspector cannot reuse stale face metadata"
                 (and (= 1 (car result))
                      (string-contains (cdr result) "Command failed")
                      (string-contains (cdr result) failed-inspector)
                      (string-contains (cdr result) "\"inspect\"")))))))
        (test-equal "Failed builds preserve the entire previous site"
          snapshot (published-files))
        (let* ((external-base
                "https://assets.brsvh.org/chinese-fonts-overlay/images/")
               (external-assets
                "https://assets.brsvh.org/chinese-fonts-overlay/assets/")
               (english-digest
                (vector-ref (cdar (published-samples "english")) 0))
               (result
                (build-result catalog inputs revision external-base ""
                              temporary external-assets)))
          (test-assert
            "External image and asset bases emit separate assets and rewrite URLs"
            (and (zero? (car result))
                 (null? (files-under (string-append output "/assets")))
                 (pair? (files-under (string-append temporary "/assets")))
                 (pair? (files-under
                         (string-append temporary "/assets/packages")))
                 (pair? (files-under
                         (string-append temporary "/previews/images")))
                 (let ((external-page
                        (read-text (string-append output "/index.html")))
                       (external-manual
                        (read-text (string-append output "/manual/index.html"))))
                   (and (string-contains
                         external-page
                         "rel=\"preconnect\" href=\"https://assets.brsvh.org\"")
                        (string-contains
                         external-page
                         (string-append "data-image-base=\""
                                        external-base "\""))
                        (string-contains
                         external-page
                         (string-append "data-package-url=\""
                                        external-assets "packages/"))
                        (string-contains
                         external-page
                         (string-append "data-bridge-url=\""
                                        external-assets "bridge."))
                        (string-contains
                         external-page
                         (string-append "src=\"" external-base
                                        english-digest ".webp\""))
                        (string-contains
                         external-manual
                         (string-append "href=\"" external-assets "style.")))))))
        (let ((bad-assets
               (build-result catalog inputs revision "" "" temporary
                             "http://assets.brsvh.org/assets/")))
          (test-assert "Reject invalid external assets base URL"
            (and (= 1 (car bad-assets))
                 (string-contains
                  (cdr bad-assets)
                  "Expected an HTTPS assets base URL ending with '/'"))))
        (let* ((batch-dir (string-append temporary "/batch-state"))
               (batch-spec (string-append temporary "/batch-spec.json"))
               (state-build (string-append temporary "/preview-state-build"))
               (state-public (string-append state-build "/public"))
               (external-base
                "https://assets.brsvh.org/chinese-fonts-overlay/images/")
               (english-digest
                (vector-ref (cdar (published-samples "english")) 0))
               (failed-tool
                (search-path (string-split (getenv "PATH") #\:) "false"))
               (render-cli
                (string-append source-root "/build-aux/render-package.scm"))
               (run-render
                (lambda (spec-file dest)
                  (command-result
                   (lambda ()
                     (system* (nonempty-env "GUILE" "guile")
                              "--no-auto-compile" "-L"
                              (string-append source-root "/module")
                              render-cli spec-file dest))))))
          (write-json
           batch-spec
           (list->vector
            (map (lambda (package)
                   `(("id" . ,(jref package "id"))
                     ("languages" . ,(jref package "languages"))
                     ("renderPath"
                      . ,(string-append temporary "/" (jref package "pname")))
                     ("previewKey" . ,(make-string 64 #\c))))
                 packages)))
          (run (nonempty-env "GUILE" "guile") "--no-auto-compile"
               "-L" (string-append source-root "/module")
               render-cli batch-spec batch-dir)
          (let* ((english-json
                  (string-append batch-dir "/"
                                 (package-preview-path "test.english")))
                 (english-webp
                  (string-append batch-dir "/images/" english-digest ".webp"))
                 (record (read-json english-json)))
            (test-assert
              "render-package.scm writes validated WebP images and records"
              (and (file-exists? english-webp)
                   (vector? (validate-image english-webp))
                   (equal? (jref record "schema") 1)
                   (equal? (jref record "package") "test.english")
                   (equal? (jref record "previewKey") (make-string 64 #\c)))))
          (let ((bad-spec (string-append temporary "/bad-spec.json"))
                (bad-dest (string-append temporary "/bad-batch"))
                (existing-file (string-append temporary "/existing-file")))
            (for-each
             (lambda (case)
               (write-json bad-spec (car case))
               (let ((result (run-render bad-spec bad-dest)))
                 (test-assert (cadr case)
                   (and (eqv? 1 (status:exit-val (car result)))
                        (string-contains (cdr result) (cddr case))
                        (not (file-exists? bad-dest))))))
             `((()
                "render-package.scm rejects non-array spec"
                . "Expected JSON array for preview batch spec")
               (#()
                "render-package.scm rejects empty spec"
                . "Expected non-empty preview batch spec")
               (#((("id" . "test.english") ("languages" . #("en"))
                   ("renderPath" . ,(string-append temporary "/english"))
                   ("previewKey" . null)))
                "render-package.scm rejects null previewKey"
                . "Invalid previewKey in preview batch spec")
               (#((("id" . "test.english") ("languages" . #("en"))
                   ("renderPath" . ,(string-append temporary "/english")))
                  (("id" . "test.english") ("languages" . #("en"))
                   ("renderPath" . ,(string-append temporary "/english"))))
                "render-package.scm rejects duplicate package ids"
                . "Duplicate package identifier in preview batch spec")))
            (write-text existing-file "keep")
            (let ((result (run-render batch-spec existing-file)))
              (test-assert
                "render-package.scm refuses non-directory destination"
                (and (eqv? 1 (status:exit-val (car result)))
                     (string-contains
                      (cdr result)
                      "Preview batch destination is not a directory")
                     (equal? (read-text existing-file) "keep")))))
          (mkdir-p state-build)
          (with-env
           "FONT_PAGES_RENDERER" failed-tool
           (lambda ()
             (with-env
              "FONT_PAGES_INSPECTOR" failed-tool
              (lambda ()
                (let ((result
                       (build-result catalog #f revision external-base
                                     batch-dir state-build)))
                  (test-assert
                    "PREVIEW_STATE builds fresh site without native tools"
                    (and (zero? (car result))
                         (null?
                          (files-under
                           (string-append state-public "/assets/images")))
                         (string-contains
                          (read-text (string-append state-public "/index.html"))
                          (string-append "src=\"" external-base
                                         english-digest ".webp\"")))))
                (let* ((english-json
                        (string-append batch-dir "/"
                                       (package-preview-path "test.english")))
                       (original (read-json english-json))
                       (faces (jarray (jref original "faces")))
                       (updated
                        (jset original "faces"
                              (list->vector
                               (cons (jset (car faces) "name"
                                           "Updated Preview Face")
                                     (cdr faces))))))
                  (write-json english-json updated)
                  (let ((rebuilt
                         (build-result catalog #f revision external-base
                                       batch-dir state-build)))
                    (test-assert
                      "PREVIEW_STATE rebuilds when a package record changes"
                      (and (zero? (car rebuilt))
                           (string-contains
                            (read-text
                             (string-append state-public "/index.html"))
                            "Updated Preview Face"))))
                  (let* ((zh-sample (vector english-digest 100 66))
                         (zh-face
                          (jset (jset (car faces) "samples"
                                      `(("zh" . ,zh-sample)
                                        ("zh-cn" . ,zh-sample)))
                                "defaultLanguage" "zh")))
                    (write-json
                     english-json
                     (jset original "faces"
                           (list->vector (cons zh-face (cdr faces)))))
                    (let ((zh-built
                           (build-result catalog #f revision external-base
                                         batch-dir state-build)))
                      (test-assert
                        "Cover prefers zh-cn over zh for SSR default reuse"
                        (and (zero? (car zh-built))
                             (string-contains
                              (read-text
                               (string-append state-public "/index.html"))
                              "data-rendered-lang=\"zh-cn\"")))))
                  (write-json
                   english-json
                   (jset original "faces"
                         (list->vector
                          (cons (jset (car faces) "weight" "bold")
                                (cdr faces)))))
                  (let ((bad-weight
                         (build-result catalog #f revision external-base
                                       batch-dir state-build)))
                    (test-assert
                      "PREVIEW_STATE rejects invalid face weight"
                      (and (= 1 (car bad-weight))
                           (string-contains
                            (cdr bad-weight) "Invalid preview face fields"))))
                  (write-json english-json (jset original "faces" #()))
                  (let ((empty-faces
                         (build-result catalog #f revision external-base
                                       batch-dir state-build)))
                    (test-assert
                      "PREVIEW_STATE rejects empty faces array"
                      (and (= 1 (car empty-faces))
                           (string-contains
                            (cdr empty-faces)
                            "Invalid preview record faces"))))
                  (write-json
                   english-json
                   (jset original "previewKey" 'null))
                  (let ((bad-key
                         (build-result catalog #f revision external-base
                                       batch-dir state-build)))
                    (test-assert
                      "PREVIEW_STATE rejects null previewKey"
                      (and (= 1 (car bad-key))
                           (string-contains
                            (cdr bad-key) "Invalid previewKey"))))
                  (let ((outside (string-append temporary "/outside.json")))
                    (write-json outside original)
                    (delete-file english-json)
                    (symlink outside english-json)
                    (let ((linked
                           (build-result catalog #f revision external-base
                                         batch-dir state-build)))
                      (test-assert
                        "PREVIEW_STATE rejects symlinked package record"
                        (and (= 1 (car linked))
                             (string-contains
                              (cdr linked)
                              "Preview record must be a regular file"))))
                    (delete-file english-json)
                    (write-json english-json original))
                  (let ((conflict
                         (build-result catalog inputs revision external-base
                                       batch-dir state-build)))
                    (test-assert
                      "PREVIEW_STATE rejects conflicting FONT_INPUTS"
                      (and (= 1 (car conflict))
                           (string-contains
                            (cdr conflict)
                            "FONT_INPUTS cannot be combined")))))
                (let ((missing-base
                       (build-result catalog #f revision "" batch-dir
                                     state-build)))
                  (test-assert "PREVIEW_STATE requires external IMAGE_BASE_URL"
                    (and (= 1 (car missing-base))
                         (string-contains
                          (cdr missing-base)
                          "External IMAGE_BASE_URL is required"))))
                (delete-file
                 (string-append batch-dir "/"
                                (package-preview-path "test.english")))
                (let ((incomplete
                       (build-result catalog #f revision external-base
                                     batch-dir state-build)))
                  (test-assert "PREVIEW_STATE rejects missing package record"
                    (and (= 1 (car incomplete))
                         (string-contains
                          (cdr incomplete) "Missing preview record"))))))))
          (let ((explicit-port-base
                 "https://assets.brsvh.org:443/chinese-fonts-overlay/images/"))
            (let ((port-result
                   (build-result catalog inputs revision explicit-port-base)))
              (test-assert "Explicit HTTPS :443 image base URL is accepted"
                (and (zero? (car port-result))
                     (string-contains
                      (read-text (string-append output "/index.html"))
                      (string-append "data-image-base=\""
                                     explicit-port-base "\""))))))
          (let ((dry-run
                 (lambda args
                   (apply capture "env"
                          "-u" "MAKEFLAGS" "-u" "PACKAGES"
                          "-u" "FONT_INPUTS" "-u" "CATALOG"
                          "-u" "REFERENCE" "-u" "MANUAL"
                          "-u" "IMAGE_BASE_URL"
                          "make" "-n" "-C" source-root "all"
                          (string-append "BUILD_DIR=" state-build)
                          (string-append "PREVIEW_STATE=" batch-dir)
                          (string-append "IMAGE_BASE_URL=" external-base)
                          args))))
            (test-assert
              "Empty CATALOG falls back to reference.json or REFERENCE"
              (and (string-contains
                    (dry-run "CATALOG=")
                    (string-append "\"" state-build "/reference.json\""))
                   (string-contains
                    (dry-run (string-append "MANUAL=" manual)
                             (string-append "REFERENCE=" manual-reference)
                             "CATALOG=")
                    (string-append "\"" manual-reference "\"")))))
          (for-each
           (lambda (case)
             (let ((result
                    (command-result
                     (lambda ()
                       (apply system* "env"
                              "-u" "MAKEFLAGS" "-u" "PACKAGES"
                              "-u" "FONT_INPUTS" "-u" "CATALOG"
                              "-u" "REFERENCE" "-u" "MANUAL"
                              "-u" "IMAGE_BASE_URL"
                              "make" "-n" "-C" source-root "all"
                              (string-append "PREVIEW_STATE=" batch-dir)
                              (car case))))))
               (test-assert (cdr case)
                 (and (not (zero? (status:exit-val (car result))))
                      (string-contains (cdr result) (cdr case))))))
           `((("PACKAGES=testPackages.english"
               ,(string-append "IMAGE_BASE_URL=" external-base))
              . "PACKAGES cannot be combined with PREVIEW_STATE")
             (("FONT_INPUTS=inputs.json"
               ,(string-append "IMAGE_BASE_URL=" external-base))
              . "FONT_INPUTS cannot be combined with PREVIEW_STATE")
             (("IMAGE_BASE_URL=")
              . "IMAGE_BASE_URL is required with PREVIEW_STATE")
             ((,(string-append "IMAGE_BASE_URL=" external-base)
               ,(string-append "MANUAL=" manual))
              . "Set REFERENCE or CATALOG with PREVIEW_STATE and MANUAL")
             ((,(string-append "IMAGE_BASE_URL=" external-base)
               ,(string-append "MANUAL=" manual) "CATALOG=")
              . "Set REFERENCE or CATALOG with PREVIEW_STATE and MANUAL"))))
        (for-each
         (lambda (url)
           (let ((bad-base (build-result catalog inputs revision url)))
             (test-assert (string-append "Reject invalid image base URL: " url)
               (and (= 1 (car bad-base))
                    (string-contains
                     (cdr bad-base)
                     "Expected an HTTPS image base URL ending with '/'")))))
         '("http://assets.brsvh.org/images/"
           "https://assets.brsvh.org/images"
           "https://assets.brsvh.org/a/../b/"
           "https://assets.brsvh.org/a//b/"
           "https://assets.brsvh.org/images/?q=1"
           "https://.../images/"
           "https://example.com:/images/"
           "https://example.999/images/"
           "https://999.999.999.999/images/"
           "https://assets.brsvh.org:99999/images/"))
        (let ((missing-image (string-append temporary "/missing.webp")))
          (render-jobs
           (list (list (string-append fixtures "/static.ttf") "0" "-" "en" "AZ"
                       missing-image)))
          (test-assert
            "Renderer rejects missing glyphs without system fallback"
            (and (not (file-exists? missing-image))
                 (file-exists? (string-append missing-image ".unsupported")))))
        (let ((invalid-job (string-append temporary "/invalid.tsv"))
              (unwritable-job (string-append temporary "/unwritable.tsv")))
          (write-text invalid-job
                      (string-append
                       fixtures "/static.ttf\tnot-an-index\t-\ten\tA\t"
                       temporary "/invalid.webp\n"))
          (write-text unwritable-job
                      (string-append
                       fixtures "/static.ttf\t0\t-\ten\tA\t"
                       temporary "/absent/sample.webp\n"))
          (for-each
           (lambda (case)
             (let ((result
                    (command-result
                     (lambda ()
                       (system* (getenv "FONT_PAGES_RENDERER") (car case))))))
               (test-assert (cdr case)
                 (and (eqv? 1 (status:exit-val (car result)))
                      (string-contains (cdr result) (cdr case))))))
           `((,invalid-job . "Invalid font face index")
             (,unwritable-job . "Cannot write")
             (,temporary . "Cannot read sample manifest"))))
        (for-each
         (lambda (case)
           (let ((result
                  (command-result
                   (lambda ()
                     (system* (getenv "FONT_PAGES_INSPECTOR") "image-info"
                              (string-append temporary "/" (car case)))))))
             (test-assert (cdr case)
               (and (eqv? 1 (status:exit-val (car result)))
                    (string-contains (cdr result) (cdr case))))))
         '(("blank.webp" . "Expected nonblank WebP")
           ("opaque.webp" . "Expected transparent WebP")
           ("edge.webp" . "Expected transparent WebP borders")
           ("lossy.webp" . "Expected static lossless WebP")
           ("truncated.webp" . "Invalid WebP pixels"))))))
  (lambda () (delete-tree temporary)))

(test-end "publication")
(exit (and (zero? (test-runner-fail-count runner))
           (zero? (test-runner-xpass-count runner))))
