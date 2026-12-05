(define-module (chinese-fonts-overlay pages preview page)
  #:use-module (chinese-fonts-overlay pages util)
  #:use-module (chinese-fonts-overlay pages preview samples)
  #:use-module (chinese-fonts-overlay pages presentation layout)
  #:use-module (ice-9 format)
  #:use-module (ice-9 string-fun)
  #:use-module (json)
  #:use-module (srfi srfi-1)
  #:export (write-preview-page!))

(define (http-url? url)
  "Accept only HTTP(S) destinations for public reference links."
  (and (string? url)
       (or (string-prefix? "http://" url) (string-prefix? "https://" url))))

(define (link url label)
  "Return an HTTP(S) link, or plain LABEL for an unsupported URL."
  (if (http-url? url) `(a (@ (href ,url)) ,label) label))

(define (icon name)
  "Reference a decorative symbol from the page's inline icon sheet."
  `(svg (@ (aria-hidden "true") (viewBox "0 0 24 24"))
        (use (@ (href ,(string-append "#icon-" name))) "")))

(define (sample-text-for tag sample)
  "Resolve the candidate sample text for TAG and compact SAMPLE vector."
  (let ((index (if (> (vector-length sample) 3) (vector-ref sample 3) 0)))
    (list-ref (candidates tag) index)))

(define (cover-preview-html face image-base)
  "Render a package's default cover sample and hooks for language enhancement."
  (let* ((tag (jref face "defaultLanguage"))
         (sample (jref (jref face "samples") tag))
         (name (jref face "name")))
    `(section
      (@ (class "cover-preview")
         (data-image-preview "cover")
         (data-face-name ,name)
         ,@(if sample `((data-rendered-lang ,tag)) '()))
      ,@(if sample
            '()
            '((p (@ (class "preview-status")
                    (data-preview-status "")
                    (role "status"))
                 "此款式暂无预览。")))
      (div (@ (data-preview-slot ""))
           ,@(if sample
                 `((div (@ (class "sample")
                           (tabindex "0")
                           (role "region")
                           (aria-label "字体预览，可横向滚动"))
                        (img (@ (src
                                 ,(string-append
                                   image-base
                                   (vector-ref sample 0)
                                   ".webp"))
                                (alt ,(string-append
                                       name
                                       "："
                                       (language-label tag)
                                       "，"
                                       (sample-text-for tag sample)))
                                (width ,(vector-ref sample 1))
                                (height ,(vector-ref sample 2))
                                (loading "lazy")))))
                 '(" "))))))

(define (notices-html notices level-labels)
  "Render visible plain-text notices with localized levels and source links."
  (if (null? notices)
      '()
      `((section
         (@ (class "package-notices") (aria-label "注意事项"))
         ,@(map (lambda (notice)
                  `(div (@ (class "package-notice")
                           (data-notice-level ,(jref notice "level")))
                        (h3 (@ (class "notice-heading"))
                            ,(icon "notice")
                            ,(jref level-labels (jref notice "level") "注意事项"))
                        (p (@ (class "notice-text")) ,(jref notice "text"))
                        ,@(if (http-url? (jref notice "url"))
                              `((p (@ (class "notice-source"))
                                   ,(link (jref notice "url") "查看原文")))
                              '())))
                notices)))))

(define (homepage-control name homepages)
  "Render direct or disclosed upstream links in their reviewed source order."
  (let* ((urls (filter http-url? (jarray homepages)))
         (label (string-append name " 上游主页")))
    (cond
     ((null? urls) "")
     ((null? (cdr urls))
      `(a (@ (class "upstream")
             (href ,(car urls))
             (aria-label ,label)
             (title ,(car urls)))
          ,(icon "arrow")))
     (else
      `(details
        (@ (class "dropdown upstream-menu"))
        (summary (@ (class "upstream upstream-toggle")
                    (aria-label ,(format #f "~a（~a 个）" label (length urls)))
                    (title "选择上游主页"))
                 ,(icon "arrow")
                 (span ,(number->string (length urls)))
                 ,(icon "down"))
        (ul (@ (class "dropdown-content menu upstream-links")
               (aria-label ,label))
            ,@(map (lambda (url)
                     `(li (a (@ (href ,url)) (span ,url) ,(icon "arrow"))))
                   urls)))))))

(define (package-html package notice-level-labels image-base manual-links)
  "Render a compact static package card with lazy detail hooks and manual link."
  (let* ((p (lambda (key) (jref package key)))
         (faces (jarray (p "faces")))
         (face-names (map (lambda (face) (jref face "name")) faces))
         (licenses (jarray (p "licenses")))
         (version (if (string-null? (p "version")) "未知" (p "version")))
         (manual-href (hash-ref manual-links (p "attribute")))
         (search
          (delete-duplicates
           (filter (lambda (text) (and (string? text) (not (string-null? text))))
                   (list (p "pname") (p "description"))))))
    (unless manual-href
      (error "Missing manual reference link for package" (p "id")))
    (site-markup
     `(article
       (@ (class "font-row")
          (id ,(p "id"))
          (data-package-url ,(p "packageUrl"))
          (data-search ,(string-join search " "))
          (data-name ,(p "displayName"))
          (data-vendor ,(p "vendor"))
          (data-cost ,(p "licenseCost"))
          (data-license
           ,(string-join (jarray (p "licenseCategories")) " "))
          (data-language
           ,(string-join (catalog-languages (jarray (p "languages"))) " "))
          (data-style ,(string-join (jarray (p "styles")) " "))
          (data-embedding ,(if (p "embedding") "true" "false")))
       (div (@ (class "row-top"))
            (div (@ (class "font-title"))
                 (h2 (@ (class "font-name")) ,(p "displayName"))
                 ,(homepage-control (p "displayName") (p "homepages")))
            (span (@ (class "vendor")) ,(p "vendorName")))
       (details
        (@ (class "face-list"))
        (summary ,(format #f "~a 款字体" (length faces)) ,(icon "down"))
        (div (@ (class "face-list-body"))
             (p (@ (class "face-names"))
                "包含款式："
                (span (@ (data-face-names ""))
                      ,(string-join face-names "、")))))
       ,(cover-preview-html (p "cover") image-base)
       (div (@ (class "row-bottom"))
            (button
             (@ (class "btn btn-ghost btn-xs copy-package")
                (type "button")
                (data-copy ,(p "attribute"))
                (data-interactive "")
                (disabled "disabled")
                (aria-label ,(string-append "复制 " (p "attribute")))
                (title "复制完整包名"))
             (code ,(p "attribute"))
             ,(icon "copy"))
            (div (@ (class "licenses"))
                 (span (@ (class "badge badge-ghost package-version"))
                       ,version)
                 (span (@ (class
                           ,(if (member (p "licenseCost")
                                        '("free" "gratisCommercialUse"))
                                "badge badge-soft badge-success cost"
                                (string-append
                                 "badge badge-soft badge-warning "
                                 "cost cost-restricted"))))
                       ,(p "licenseCostName"))
                 ,@(map (lambda (license)
                          `(span (@ (class "license"))
                                 ,(link (jref license "url")
                                        (let ((spdx (jref license "spdxId")))
                                          (if (string? spdx)
                                              spdx
                                              (jref license "name"))))))
                        licenses)
                 (span (@ (class ,(if (p "redistributable")
                                      "redistribution"
                                      "redistribution restricted")))
                       ,(icon (if (p "redistributable") "check" "lock"))
                       ,(if (p "redistributable") "可再分发" "再分发受限")))
            (a (@ (class "source") (href ,(jref (p "source") "url")))
               "源代码 "
               ,(icon "arrow")))
       ,@(notices-html (jarray (p "notices")) notice-level-labels)
       (details
        (@ (class "package-info"))
        (summary (@ (class "info-toggle"))
                 (span (@ (class "info-show")) "显示字体信息")
                 (span (@ (class "info-hide")) "隐藏字体信息")
                 ,(icon "down"))
        (div (@ (class "package-info-body"))
             (p (@ (class "package-manual-link"))
                (a (@ (href ,manual-href))
                   "在手册中查看完整字体信息 →"))))))))

(define (facet-label-content text)
  "Prefer wrapping between names and qualifiers when each fits the option."
  (define (find-group start)
    "Find the next unnested bracket pair using Unicode character positions."
    (and (< start (string-length text))
         (let* ((opening (string-ref text start))
                (pair (assv opening
                            '((#\（ . #\）) (#\( . #\)) (#\「 . #\」)
                              (#\『 . #\』) (#\【 . #\】) (#\《 . #\》))))
                (end (and pair
                          (string-index
                           text
                           (lambda (character)
                             (or (char=? character opening)
                                 (char=? character (cdr pair))))
                           (+ start 1)))))
           (if (and end (char=? (string-ref text end) (cdr pair)))
               (cons start (+ end 1))
               (find-group (+ start 1))))))
  (let ((group (find-group 0)))
    (if group
        (append
         (if (zero? (car group))
             '()
             `((span (@ (class "facet-phrase"))
                     ,(substring text 0 (car group)))))
         `((span (@ (class "facet-phrase"))
                 ,(substring text (car group) (cdr group))))
         (facet-label-content (substring text (cdr group))))
        (list text))))

(define (facet-html key title labels defaults limit chips?)
  "Render a multiselect facet with select-all and collapsible extra choices."
  (define (choice entry)
    (let ((id (string-append key "-" (car entry))))
      `(label (@ (class ,(if chips? "facet-chip" "check-option")) (for ,id))
              (input (@ (id ,id)
                        (type "checkbox")
                        (value ,(car entry))
                        (class "checkbox checkbox-primary checkbox-xs")
                        (data-choice ,key)
                        ,@(if (member (car entry) defaults)
                              '((checked "checked"))
                              '())))
              (span ,@(facet-label-content (cdr entry))))))
  (site-markup
   `(fieldset
     (@ (class "facet")
        (id ,key)
        (data-facet ,key)
        (data-default ,(string-join defaults ","))
        (data-interactive "")
        (disabled "disabled"))
     (legend ,title)
     (label (@ (class "facet-all"))
            (input (@ (type "checkbox")
                      (class "checkbox checkbox-primary checkbox-xs")
                      (data-select-all ,key)
                      (aria-label ,(string-append "全选" title))
                      ,@(if (and (pair? labels)
                                 (every (lambda (entry)
                                          (member (car entry) defaults))
                                        labels))
                            '((checked "checked"))
                            '())))
            "全选")
     (div (@ (class ,(if chips? "facet-options" "check-options")))
          ,@(if (null? labels)
                '("")
                (append
                 (map choice (take labels (min limit (length labels))))
                 (if (> (length labels) limit)
                     `((div (@ (class "facet-extra")
                               (id ,(string-append key "-extra"))
                               (hidden "hidden"))
                            ,@(map choice (drop labels limit))))
                     '()))))
     ,@(if (> (length labels) limit)
           `((button
              (@ (class "btn btn-ghost btn-xs facet-toggle")
                 (type "button")
                 (data-facet-toggle ,key)
                 (aria-expanded "false")
                 (aria-controls ,(string-append key "-extra")))
              (span "展开")
              ,(icon "down")))
           '()))))

(define (vendor-label name)
  "Use the reviewed Chinese vendor name in compact sidebar choices."
  (let ((start (string-rindex name #\（))
        (end (- (string-length name) 1)))
    (if (and start (< (+ start 1) end)
             (char=? (string-ref name end) #\）)
             (not (string-index name #\） (+ start 1) end)))
        (substring name (+ start 1) end)
        name)))

(define (sample-texts-map languages)
  "Build candidate sample-text arrays for every language present plus unknown."
  (map (lambda (tag)
         (cons tag (list->vector (candidates tag))))
       (delete-duplicates (append (map car languages) '("unknown")))))

(define (escape-attribute value)
  "Escape HTML attribute special characters in VALUE."
  (let* ((s (string-replace-substring value "&" "&amp;"))
         (s (string-replace-substring s "\"" "&quot;"))
         (s (string-replace-substring s "<" "&lt;")))
    (string-replace-substring s ">" "&gt;")))

(define (write-preview-page! catalog destination image-base assets-prefix
                             assets manual-links)
  "Write the interactive preview page with compact static package cards."
  (let* ((packages (jarray (jref catalog "packages")))
         (languages (jref catalog "languageLabels"))
         (revision (jref catalog "sourceRevision"))
         (vendors
          (prioritize-entries
           '("tsangertype" "trionestype" "lxgw" "alibaba")
           (map (lambda (entry)
                  (cons (car entry) (vendor-label (cdr entry))))
                (jref catalog "vendors"))))
         (costs (prioritize-entries
                 '("gratisCommercialUse" "gratisPersonalUse" "paid" "free")
                 (jref catalog "licenseCostLabels")))
         (licenses
          (append
           '(("open" . "开源许可") ("proprietary" . "专有许可"))
           (if (any (lambda (p)
                      (member
                       "unknown"
                       (jarray (jref p "licenseCategories"))))
                    packages)
               '(("unknown" . "未知"))
               '())))
         (bridge-url (asset-url assets-prefix assets "bridge.js"))
         (hoot-base (asset-url assets-prefix assets "hoot-dir"))
         (substitutions
          `(("<!-- site-presentation -->"
             . ,(site-presentation-head assets-prefix assets 'preview))
            ("@BRIDGE_URL@" . ,(escape-attribute bridge-url))
            ("@HOOT_BASE@" . ,(escape-attribute hoot-base))
            ("<!-- site-loader -->" . ,(site-loader))
            ("<!-- site-header -->" . ,(site-header "./" 'preview))
            ("<!-- site-footer -->"
             . ,(site-footer assets-prefix assets revision))
            ("<!-- facets -->"
             . ,(string-append
                 (facet-html "language" "语言" languages '("zh-cn") 6 #t)
                 (facet-html
                  "style"
                  "风格"
                  (prioritize-entries
                   '("sans" "serif" "hei" "song" "kai" "fangsong"
                     "mono" "rounded")
                   (jref catalog "styleLabels"))
                  '("sans")
                  8
                  #t)
                 (facet-html "vendor" "字库" vendors (map car vendors) 4 #t)
                 (facet-html "cost" "费用" costs (map car costs) 4 #f)
                 (facet-html "license" "许可类别" licenses '("open") 3 #f)))
            ("<!-- count -->" . ,(number->string (length packages)))
            ("<!-- language-labels -->"
             . ,(string-append
                 "<script id=\"language-labels\" type=\"application/json\">"
                 (string-replace-substring
                  (scm->json-string
                   (if (assoc "unknown" languages)
                       languages
                       (append languages
                               (list (cons "unknown"
                                           (language-label "unknown"))))))
                  "<" "\\u003c")
                 "</script>"))
            ("<!-- sample-texts -->"
             . ,(string-append
                 "<script id=\"sample-texts\" type=\"application/json\""
                 " data-image-base=\"" (escape-attribute image-base) "\">"
                 (string-replace-substring
                  (scm->json-string (sample-texts-map languages))
                  "<" "\\u003c")
                 "</script>"))
            ("<!-- packages -->"
             . ,(string-join
                 (map (lambda (package)
                        (package-html package
                                      (jref catalog "noticeLevelLabels")
                                      image-base
                                      manual-links))
                      packages)
                 "\n"))))
         (page (substitute-template (read-text (web-file "index.html"))
                                    substitutions)))
    (write-text (string-append destination "/index.html") page)))
