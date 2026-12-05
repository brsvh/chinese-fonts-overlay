(define-module (chinese-fonts-overlay pages presentation layout)
  #:use-module (chinese-fonts-overlay pages util)
  #:use-module (sxml simple)
  #:use-module (srfi srfi-1)
  #:use-module (web uri)
  #:export (web-file substitute-template source-repository site-header
                     site-footer site-markup site-presentation-head
                     site-loader asset-url))

(define (web-file name)
  "Resolve NAME relative to the matching compiled browser assets."
  (string-append
   (or (nonempty-env "FONT_PAGES_WEB") (error "FONT_PAGES_WEB is not set"))
   "/"
   name))

(define (substitute-template template substitutions)
  "Replace literal template markers once without locale-sensitive offsets."
  (call-with-output-string
   (lambda (port)
     (let loop ((start 0))
       (let ((next
              (fold (lambda (entry found)
                      (let ((position
                             (string-contains template (car entry) start)))
                        (if (and position
                                 (or (not found) (< position (car found))))
                            (cons position entry)
                            found)))
                    #f substitutions)))
         (if next
             (begin
               (display (substring template start (car next)) port)
               (display (cddr next) port)
               (loop (+ (car next) (string-length (cadr next)))))
             (display (substring template start) port)))))))

(define source-repository "https://github.com/brsvh/chinese-fonts-overlay")

(define (asset-url assets-prefix assets name)
  "Resolve logical asset NAME against ASSETS-PREFIX using the hashed ASSETS map."
  (let ((entry (assoc name assets)))
    (unless entry
      (error "Missing hashed site asset" name))
    (string-append assets-prefix (cdr entry))))

(define (https-origin url)
  "Extract the scheme://host[:port] origin from an HTTPS URL, or #f."
  (and (string-prefix? "https://" url)
       (let* ((uri (string->uri url))
              (host (and uri (uri-host uri)))
              (port (and uri (uri-port uri))))
         (and host
              (string-append "https://"
                             host
                             (if port
                                 (string-append ":" (number->string port))
                                 ""))))))

(define (site-presentation-head assets-prefix assets view)
  "Share the early font gate and hashed resources for VIEW under ASSETS-PREFIX."
  (let ((origin (https-origin assets-prefix))
        (href (lambda (name) (asset-url assets-prefix assets name))))
    (string-append
     (read-text (web-file "startup-head.html"))
     (site-markup
      `(,@(if origin
              `((link (@ (rel "preconnect") (href ,origin)
                         (crossorigin "anonymous"))))
              '())
        (link (@ (rel "preload") (as "font") (type "font/ttf")
                 (crossorigin "anonymous")
                 (href ,(href "yuyang-regular.ttf"))))
        (link (@ (rel "preload") (as "font") (type "font/ttf")
                 (crossorigin "anonymous")
                 (href ,(href "yuyang-medium.ttf"))))
        ,@(if (assoc "concourse_ot_3_book.woff2" assets)
              (map (lambda (name)
                     `(link (@ (rel "preload") (as "font") (type "font/woff2")
                               (crossorigin "anonymous")
                               (href ,(href name)))))
                   '("concourse_ot_3_book.woff2"
                     "triplicate_a_code_regular.woff2"))
              '())
        ,@(if (eq? view 'preview)
              `((link (@ (rel "modulepreload")
                         (href ,(href "navigation.js"))))
                (link (@ (rel "modulepreload")
                         (href ,(href "bridge.js"))))
                (link (@ (rel "preload") (as "fetch")
                         (crossorigin "anonymous")
                         (href ,(string-append (href "hoot-dir")
                                               "main.wasm")))))
              '())
        (link (@ (rel "stylesheet") (crossorigin "anonymous")
                 (href ,(href "fonts.css"))))
        (link (@ (rel "stylesheet") (crossorigin "anonymous")
                 (href ,(href "style.css"))))
        (script (@ (defer "defer") (crossorigin "anonymous")
                   (src ,(href "presentation.js"))) "")
        (script (@ (type "module") (src ,(href "navigation.js"))) ""))))))

(define (site-loader)
  "Render the initial loading indicator, hidden when JavaScript is disabled."
  (site-markup
   '(div (@ (id "page-loader") (role "status") (aria-live "polite"))
         (span (@ (class "startup-spinner") (aria-hidden "true")) "")
         (span "正在加载..."))))

(define (site-markup tree)
  "Serialize a shared HTML component with escaped text and attributes."
  (call-with-output-string (lambda (port) (sxml->xml tree port))))

(define (site-header prefix current)
  "Render shared navigation relative to PREFIX, selecting CURRENT."
  (define (navigation destination label page)
    `(a (@ (href ,destination) (data-section ,(symbol->string page))
           ,@(if (eq? current page) '((aria-current "page")) '()))
        ,label))
  (site-markup
   `(header
     (@ (class "header"))
     (a (@ (class "brand") (href ,prefix) (aria-label "Nix中文字体包首页"))
        (img (@ (class "mark") (src ,(string-append prefix "favicon.svg"))
                (width "34") (height "34") (alt "")))
        (span (span (@ (class "brand-title")) "Nix中文字体包")
              (span (@ (class "brand-sub")) "chinese-fonts-overlay")))
     (nav (@ (class "nav") (aria-label "主导航"))
          ,(navigation prefix "字体预览" 'preview)
          ,(navigation (string-append prefix "manual/index.html")
                       "使用手册" 'manual)
          (a (@ (href ,source-repository)) "源码仓库 ↗"))
     (a (@ (class "mobile-page-link")
           (data-section ,(if (eq? current 'manual) "preview" "manual"))
           (href ,(if (eq? current 'manual) prefix
                      (string-append prefix "manual/index.html"))))
        ,(if (eq? current 'manual) "字体预览" "使用手册"))
     ,(if (eq? current 'manual)
          `(label (@ (class "btn btn-ghost btn-sm mobile-filter")
                     (for "manual-menu-toggle")) "目录")
          `(button (@ (id "sidebar-toggle")
                      (class "btn btn-ghost btn-sm mobile-filter")
                      (type "button") (aria-controls "sidebar")
                      (aria-expanded "false") (data-interactive "")
                      (disabled "disabled")) "筛选")))))

(define (site-notices assets-prefix assets)
  "Render the shared notice with hashed license links under ASSETS-PREFIX."
  (substitute-template
   (read-text (web-file "notices-dialog.html"))
   `(("<!-- tsanger-license -->"
      . ,(site-markup
          `(a (@ (href ,(asset-url assets-prefix assets "tsanger-license.pdf")))
              "《仓耳字库免费开源字体授权声明》"))))))

(define (site-footer assets-prefix assets revision)
  "Render the common footer using hashed ASSETS under ASSETS-PREFIX and REVISION."
  (unless (valid-revision? revision)
    (error "Expected a source revision for the site footer" revision))
  (let ((base (string-append source-repository "/blob/" revision))
        (separator
         '(span (@ (class "footer-separator") (aria-hidden "true")) "")))
    (string-append
     (site-markup
      `(footer
        (@ (class "site-footer") (data-revision ,revision) (aria-label "网站信息"))
        (a (@ (href ,(string-append source-repository "/tree/" revision))
              (aria-label ,(string-append "源码树 " (substring revision 0 10))))
           (code ,(substring revision 0 10)))
        ,separator
        (span "由 " (a (@ (href "https://spritely.institute/hoot/")) "Hoot")
              " 驱动")
        ,separator
        (a (@ (class "site-license") (href ,(string-append base "/COPYING")))
           "网站许可 "
           (img (@ (src ,(asset-url assets-prefix assets "cc0.svg"))
                   (width "80") (height "15") (alt "CC0 1.0"))))
        ,separator
        (button (@ (type "button") (aria-haspopup "dialog")
                   (commandfor "site-notices") (command "show-modal"))
                "第三方声明")))
     (site-notices assets-prefix assets))))
