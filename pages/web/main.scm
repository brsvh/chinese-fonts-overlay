(use-modules (catalog filters) (catalog host) (catalog manifests)
             (hoot ffi) (srfi srfi-9) (srfi srfi-13))

(define (fit-option-label! label)
  "Keep balanced lines at the largest fitting size, in 1/32 em increments."
  (define (set-size! steps)
    (set-style! label "font-size"
                (string-append (number->string (/ steps 32.0)) "em")))
  (set-size! 32)
  (unless (= 1 (text-fits? label))
    (let loop ((low 1) (high 31))
      (if (>= low high)
          (set-size! low)
          (let ((middle (quotient (+ low high 1) 2)))
            (set-size! middle)
            (if (= 1 (text-fits? label))
                (loop middle high)
                (loop low (- middle 1))))))))

(define package-uis #())

(define chosen-languages '())

(define language-labels #f)

(define sample-texts #f)

(define image-base "assets/images/")

(define-record-type <preview-state>
  (make-preview-state pkg-index face-index row slot status retry
                      rendered-lang generation selection ready? timers)
  preview-state?
  (pkg-index preview-pkg-index)
  (face-index preview-face-index)
  (row preview-row)
  (slot preview-slot)
  (status preview-status-el set-preview-status-el!)
  (retry preview-retry-el set-preview-retry-el!)
  (rendered-lang preview-rendered-lang)
  (generation preview-generation set-preview-generation!)
  (selection preview-selection set-preview-selection!)
  (ready? preview-ready? set-preview-ready!)
  (timers preview-timers set-preview-timers!))

(define-record-type <package-ui>
  (make-package-ui index row url cover-state cover-observed?
                   face-list face-body faces-loaded? faces-loading?
                   face-states info-details info-body info-loaded?
                   info-loading?)
  package-ui?
  (index package-ui-index)
  (row package-ui-row)
  (url package-ui-url)
  (cover-state package-cover-state)
  (cover-observed? package-cover-observed? set-package-cover-observed!)
  (face-list package-face-list)
  (face-body package-face-body)
  (faces-loaded? package-faces-loaded? set-package-faces-loaded!)
  (faces-loading? package-faces-loading? set-package-faces-loading!)
  (face-states package-face-states set-package-face-states!)
  (info-details package-info-details)
  (info-body package-info-body)
  (info-loaded? package-info-loaded? set-package-info-loaded!)
  (info-loading? package-info-loading? set-package-info-loading!))

(define change-generation 0)
(define change-applied? #f)
(define finishing-change? #f)
(define presentation-ready? #f)
(define waiting-previews '())

(define (finish-change!)
  "Reveal the latest result set once its visible previews have settled."
  (when (and change-applied? presentation-ready? (not finishing-change?)
             (null? (filter (lambda (state) (not (preview-ready? state)))
                            waiting-previews)))
    (set! finishing-change? #t)
    (let ((generation change-generation))
      (after-paint!
       (procedure->external
        (lambda ()
          (when (= generation change-generation)
            (set! change-applied? #f)
            (set-attribute! (element-by-id "preview-content")
                            "aria-busy" "false")
            (set-inert! (element-by-id "preview-content") 0)
            (set-hidden! (element-by-id "preview-loading") 1)
            (finish-startup!))))))))

(define (ensure-status! state)
  "Return STATE's status element, creating it lazily when needed."
  (or (preview-status-el state)
      (let ((existing
             (and (= 1 (element-has? (preview-row state)
                                     "[data-preview-status]"))
                  (element-query (preview-row state) "[data-preview-status]"))))
        (if existing
            (begin
              (set-preview-status-el! state existing)
              existing)
            (let ((status (create-element "p")))
              (set-attribute! status "class" "preview-status")
              (set-attribute! status "data-preview-status" "")
              (set-attribute! status "role" "status")
              (prepend-child! (preview-row state) status)
              (set-preview-status-el! state status)
              status)))))

(define (ensure-retry! state)
  "Return STATE's retry button, creating it lazily when needed."
  (or (preview-retry-el state)
      (let ((button (create-element "button")))
        (set-attribute! button "class" "btn btn-ghost btn-xs")
        (set-attribute! button "data-preview-retry" "")
        (set-attribute! button "data-pkg-idx"
                        (number->string (preview-pkg-index state)))
        (set-attribute! button "data-face-idx"
                        (if (preview-face-index state)
                            (number->string (preview-face-index state))
                            "cover"))
        (set-attribute! button "type" "button")
        (set-text! button "重试加载")
        (append-child! (preview-row state) button)
        (set-preview-retry-el! state button)
        button)))

(define (preview-status! state message retry? loading?)
  "Expose a face's loading, missing or failure state and its retry action."
  (let ((status (if (and (string-null? message) (not (preview-status-el state)))
                    #f
                    (ensure-status! state))))
    (when status
      (if loading?
          (let ((spinner (create-element "span"))
                (label (create-element "span")))
            (clear-children! status)
            (set-attribute! spinner "class" "loading loading-spinner loading-sm")
            (set-attribute! spinner "aria-hidden" "true")
            (set-text! label message)
            (append-child! status spinner)
            (append-child! status label))
          (set-text! status message))
      (set-hidden! status (if (string-null? message) 1 0)))
    (if retry?
        (set-hidden! (ensure-retry! state) 0)
        (when (preview-retry-el state)
          (set-hidden! (preview-retry-el state) 1)))
    (set-preview-ready! state (not loading?))
    (finish-change!)))

(define (invalidate-preview! state)
  "Invalidate callbacks and remove images belonging to a previous selection."
  (for-each clear-timer! (preview-timers state))
  (set-preview-timers! state '())
  (set-preview-generation! state (+ 1 (preview-generation state)))
  (set-preview-selection! state #f)
  (set-preview-ready! state #f)
  (clear-children! (preview-slot state)))

(define (sample-image-url entry)
  "Build the preview image URL for a compact manifest ENTRY."
  (string-append image-base (json-at entry 0) ".webp"))

(define (sample-text tag entry)
  "Resolve the localized sample text for TAG and compact manifest ENTRY."
  (let* ((texts (json-array sample-texts tag))
         (raw (if (> (json-length entry) 3) (json-at entry 3) ""))
         (parsed (and (not (string-null? raw)) (string->number raw)))
         (index (if (and (exact-integer? parsed)
                         (>= parsed 0)
                         (< parsed (json-length texts)))
                    parsed
                    0)))
    (json-at texts index)))

(define (sample-groups data languages cover?)
  "Group LANGUAGES sharing an image; a cover shows only the first match."
  (let loop ((tags languages) (groups '()))
    (if (or (null? tags) (and cover? (pair? groups)))
        groups
        (let* ((tag (car tags))
               (entry (json-array data tag)))
          (if (or (< (json-length entry) 3)
                  (string-null? (json-at entry 0)))
              (loop (cdr tags) groups)
              (let* ((url (sample-image-url entry))
                     (found (assoc url groups)))
                (if found
                    (begin
                      (set-cdr! found (append (cdr found) (list tag)))
                      (loop (cdr tags) groups))
                    (loop (cdr tags)
                          (append groups (list (list url tag)))))))))))

(define (show-images! state data groups generation retry?)
  "Load selected images, keeping successes and reporting partial failures."
  (let ((remaining (length groups))
        (failed? #f)
        (cover? (not (preview-face-index state))))
    (define (current?) (= generation (preview-generation state)))
    (for-each
     (lambda (group)
       (let* ((tags (cdr group))
              (tag (car tags))
              (entry (json-array data tag))
              (labels
               (string-join
                (map (lambda (tag) (json-text language-labels tag)) tags)
                "、"))
              (caption #f)
              (box (create-element "div"))
              (image (create-element "img"))
              (timer 0)
              (settled? #f))
         (define (finish success?)
           (unless settled?
             (set! settled? #t)
             (clear-timer! timer)
             (when (current?)
               (set! remaining (- remaining 1))
               (unless success? (set! failed? #t))
               (when caption (set-hidden! caption (if success? 0 1)))
               (set-hidden! box (if success? 0 1))
               (when (= remaining 0)
                 (preview-status!
                  state
                  (if failed? "部分预览图片加载失败或超时。" "")
                  failed? #f)))))
         (unless cover?
           (let ((many? (> (length tags) 3)))
             (set! caption (create-element (if many? "details" "p")))
             (set-attribute! caption "class" "sample-language")
             (if many?
                 (let ((summary (create-element "summary"))
                       (text (create-element "p")))
                   (set-text!
                    summary
                    (string-append
                     (json-text language-labels (car tags))
                     "等 "
                     (number->string (length tags))
                     " 种语言"))
                   (append-child! caption summary)
                   (set-text! text labels)
                   (append-child! caption text))
                 (set-text! caption labels))
             (set-hidden! caption 1)
             (append-child! (preview-slot state) caption)))
         (set-attribute! box "class" "sample")
         (set-attribute! box "tabindex" "0")
         (set-attribute! box "role" "region")
         (set-attribute! box "aria-label" "字体预览，可横向滚动")
         (set-attribute!
          image
          "alt"
          (string-append
           (element-attribute (preview-row state) "data-face-name")
           "："
           labels
           "，"
           (sample-text tag entry)))
         (set-attribute! image "width" (json-at entry 1))
         (set-attribute! image "height" (json-at entry 2))
         (set-hidden! box 1)
         (listen! image "load" (lambda () (finish #t)))
         (listen! image "error" (lambda () (finish #f)))
         (append-child! box image)
         (append-child! (preview-slot state) box)
         (set! timer
               (start-timer
                30000
                (procedure->external (lambda () (finish #f)))))
         (set-preview-timers! state (cons timer (preview-timers state)))
         (set-attribute!
          image
          "src"
          (string-append
           (car group)
           (if retry? (string-append "?retry=" (timestamp)) "")))))
     groups)))

(define (reuse-ssr-cover! state)
  "Reuse the statically rendered default cover image without refetching JSON."
  (let ((generation (preview-generation state)))
    (set-preview-selection! state chosen-languages)
    (if (= 1 (element-has? (preview-slot state) "img"))
        (let* ((image (element-query (preview-slot state) "img"))
               (status (image-status image)))
          (cond
           ((= status 1)
            (preview-status! state "" #f #f))
           ((= status -1)
            (clear-children! (preview-slot state))
            (preview-status! state "部分预览图片加载失败或超时。" #t #f))
           (else
            (let ((timer 0)
                  (settled? #f))
              (define (finish success?)
                (unless settled?
                  (set! settled? #t)
                  (clear-timer! timer)
                  (when (= generation (preview-generation state))
                    (unless success?
                      (clear-children! (preview-slot state)))
                    (preview-status!
                     state
                     (if success? "" "部分预览图片加载失败或超时。")
                     (not success?) #f))))
              (set-preview-ready! state #f)
              (set-attribute! image "loading" "eager")
              (listen! image "load" (lambda () (finish #t)))
              (listen! image "error" (lambda () (finish #f)))
              (set! timer
                    (start-timer
                     30000
                     (procedure->external (lambda () (finish #f)))))
              (set-preview-timers! state (list timer))))))
        (preview-status! state "" #f #f))))

(define (samples-for-state data state)
  "Extract the sample map for STATE from a per-package detail JSON DATA."
  (if (preview-face-index state)
      (json-object (json-array-ref (json-array data "faces")
                                   (preview-face-index state))
                   "s")
      (json-object data "cover")))

(define (show-preview! state pkg retry?)
  "Render selected languages, reusing matching SSR covers without refetching."
  (cond
   ((and (not retry?) (equal? (preview-selection state) chosen-languages))
    #t)
   ((and (not (preview-face-index state))
         (string-null? (preview-rendered-lang state)))
    (set-preview-selection! state chosen-languages)
    (preview-status! state "此款式暂无预览。" #f #f))
   ((and (not retry?)
         (not (preview-face-index state))
         (not (preview-selection state))
         (not (string-null? (preview-rendered-lang state)))
         (= (length chosen-languages) 1)
         (string=? (car chosen-languages) (preview-rendered-lang state)))
    (reuse-ssr-cover! state))
   (else
    (invalidate-preview! state)
    (let ((generation (preview-generation state)) (selection chosen-languages))
      (set-preview-selection! state selection)
      (preview-status! state "正在加载预览图片…" #f #t)
      (request-manifest!
       (package-ui-url pkg)
       (lambda (data)
         (when (= generation (preview-generation state))
           (let* ((samples (samples-for-state data state))
                  (groups (sample-groups samples selection
                                         (not (preview-face-index state)))))
             (if (null? groups)
                 (preview-status! state
                                  (if (= 1 (json-empty? samples))
                                      "此款式暂无预览。"
                                      "此款式暂无所选语言样图。")
                                  #f #f)
                 (show-images! state samples groups generation retry?)))))
       (lambda ()
         (when (= generation (preview-generation state))
           (preview-status! state "预览索引加载失败或超时。" #t #f))))))))

(define (make-loading-status message)
  "Build a compact inline loading status paragraph with spinner."
  (let ((status (create-element "p"))
        (spinner (create-element "span"))
        (label (create-element "span")))
    (set-attribute! status "class" "preview-status detail-status")
    (set-attribute! status "data-detail-status" "")
    (set-attribute! status "role" "status")
    (set-attribute! spinner "class" "loading loading-spinner loading-sm")
    (set-attribute! spinner "aria-hidden" "true")
    (set-text! label message)
    (append-child! status spinner)
    (append-child! status label)
    status))

(define (clear-detail-feedback! container)
  "Remove temporary loading or error feedback nodes from CONTAINER."
  (for-each
   (lambda (selector)
     (let loop ()
       (when (= 1 (element-has? container selector))
         (remove-element! (element-query container selector))
         (loop))))
   '("[data-detail-status]" "[data-detail-retry]")))

(define (show-detail-error! container pkg kind message prepend?)
  "Show an actionable error message and retry button inside CONTAINER."
  (clear-detail-feedback! container)
  (let ((status (create-element "p"))
        (button (create-element "button")))
    (set-attribute! status "class" "preview-status detail-status")
    (set-attribute! status "data-detail-status" "")
    (set-attribute! status "role" "status")
    (set-text! status message)
    (set-attribute! button "class" "btn btn-ghost btn-xs detail-retry")
    (set-attribute! button "data-preview-retry" "")
    (set-attribute! button "data-detail-retry" "")
    (set-attribute! button "data-retry-kind" kind)
    (set-attribute! button "data-pkg-idx"
                    (number->string (package-ui-index pkg)))
    (set-attribute! button "type" "button")
    (set-text! button "重试加载")
    (if prepend?
        (begin
          (prepend-child! container button)
          (prepend-child! container status))
        (begin
          (append-child! container status)
          (append-child! container button)))))

(define (create-face-state pkg face-index face-name)
  "Create a DOM section and preview state for one lazily expanded face."
  (let ((section (create-element "section"))
        (heading (create-element "h3"))
        (status (create-element "p"))
        (slot (create-element "div"))
        (retry (create-element "button")))
    (set-attribute! section "class" "face-item")
    (set-attribute! section "data-image-preview" "face")
    (set-attribute! section "data-face-name" face-name)
    (set-attribute! heading "class" "face-caption")
    (set-text! heading face-name)
    (set-attribute! status "class" "preview-status")
    (set-attribute! status "data-preview-status" "")
    (set-attribute! status "role" "status")
    (set-hidden! status 1)
    (set-attribute! slot "data-preview-slot" "")
    (set-attribute! retry "class" "btn btn-ghost btn-xs")
    (set-attribute! retry "data-preview-retry" "")
    (set-attribute! retry "data-pkg-idx"
                    (number->string (package-ui-index pkg)))
    (set-attribute! retry "data-face-idx" (number->string face-index))
    (set-attribute! retry "type" "button")
    (set-hidden! retry 1)
    (set-text! retry "重试加载")
    (append-child! section heading)
    (append-child! section status)
    (append-child! section slot)
    (append-child! section retry)
    (let ((state (make-preview-state (package-ui-index pkg) face-index
                                     section slot status retry ""
                                     0 #f #f '())))
      (observe!
       section
       (procedure->external
        (lambda (visible)
          (when (and (= visible 1) (pair? chosen-languages)
                     (= 1 (in-viewport? section 500)))
            (show-preview! state pkg #f)))))
      state)))

(define (load-face-list! pkg)
  "Lazily fetch and populate all faces for PKG when its disclosure opens."
  (cond
   ((package-faces-loaded? pkg)
    (load-nearby-previews!))
   ((package-faces-loading? pkg)
    #t)
   (else
    (set-package-faces-loading! pkg #t)
    (let ((body (package-face-body pkg)))
      (clear-detail-feedback! body)
      (append-child! body (make-loading-status "正在加载字体款式…"))
      (request-manifest!
       (package-ui-url pkg)
       (lambda (data)
         (let* ((faces (json-array data "faces"))
                (count (json-length faces))
                (states (make-vector count #f)))
           (clear-children! body)
           (let loop ((i 0))
             (when (< i count)
               (let* ((face (json-array-ref faces i))
                      (state (create-face-state pkg i (json-text face "n"))))
                 (vector-set! states i state)
                 (append-child! body (preview-row state)))
               (loop (+ i 1))))
           (set-package-face-states! pkg states)
           (set-package-faces-loaded! pkg #t)
           (set-package-faces-loading! pkg #f)
           (when (= 1 (details-open? (package-face-list pkg)))
             (load-nearby-previews!))))
       (lambda ()
         (set-package-faces-loading! pkg #f)
         (show-detail-error! body pkg "face-list"
                             "字体款式列表加载失败或超时。" #f)))))))

(define (append-dl-pair! dl term value class-name)
  "Append a <dt>/<dd> pair to DL, applying optional CLASS-NAME to <dd>."
  (let ((dt (create-element "dt"))
        (dd (create-element "dd")))
    (set-text! dt term)
    (when class-name (set-attribute! dd "class" class-name))
    (set-text! dd value)
    (append-child! dl dt)
    (append-child! dl dd)))

(define (json-string-list array)
  "Convert a JSON string ARRAY into a Scheme list of strings."
  (let loop ((i (- (json-length array) 1)) (result '()))
    (if (< i 0)
        result
        (loop (- i 1) (cons (json-at array i) result)))))

(define (load-package-info! pkg)
  "Lazily fetch and render PKG's metadata <dl> above its manual link."
  (unless (or (package-info-loaded? pkg) (package-info-loading? pkg))
    (set-package-info-loading! pkg #t)
    (let ((body (package-info-body pkg)))
      (clear-detail-feedback! body)
      (prepend-child! body (make-loading-status "正在加载字体信息…"))
      (request-manifest!
       (package-ui-url pkg)
       (lambda (data)
         (let* ((info (json-object data "info"))
                (desc (json-text info "desc"))
                (long-desc (json-text info "long"))
                (ver (json-text info "ver"))
                (styles (json-string-list (json-array info "styles")))
                (langs (json-string-list (json-array info "langs")))
                (lang-names
                 (map (lambda (tag) (json-text language-labels tag)) langs))
                (dl (create-element "dl")))
           (clear-detail-feedback! body)
           (set-attribute! dl "class" "package-metadata")
           (append-dl-pair! dl "字体介绍：" desc #f)
           (append-dl-pair! dl "字体详细介绍："
                            (if (string-null? long-desc)
                                "暂无详细介绍。"
                                long-desc)
                            "notice-text")
           (append-dl-pair! dl "版本：" ver #f)
           (append-dl-pair! dl "风格：" (string-join styles "、") #f)
           (append-dl-pair! dl "支持语言："
                            (if (null? lang-names)
                                "未检测到语言覆盖。"
                                (string-join lang-names "、"))
                            #f)
           (prepend-child! body dl)
           (set-package-info-loaded! pkg #t)
           (set-package-info-loading! pkg #f)))
       (lambda ()
         (set-package-info-loading! pkg #f)
         (show-detail-error! body pkg "package-info"
                             "字体信息加载失败或超时。" #t))))))

(define (resize-previews!)
  "Set the actual image height; overflow remains horizontally scrollable."
  (let ((value (element-value (element-by-id "size"))))
    (set-style!
     (element-by-id "packages")
     "--sample"
     (string-append value "px"))
    (set-text! (element-by-id "size-value") value)))

(define (nearby-preview-pairs margin)
  "Return (state . pkg) pairs for visible previews within MARGIN px of viewport."
  (let loop ((indices (visible-package-indices)) (result '()))
    (if (null? indices)
        (reverse result)
        (let* ((pkg (vector-ref package-uis (car indices)))
               (next
                (if (= 1 (details-open? (package-face-list pkg)))
                    (if (package-faces-loaded? pkg)
                        (let ((states (package-face-states pkg)))
                          (let inner ((i 0) (acc result))
                            (if (= i (vector-length states))
                                acc
                                (let ((state (vector-ref states i)))
                                  (inner (+ i 1)
                                         (if (= 1 (in-viewport?
                                                   (preview-row state) margin))
                                             (cons (cons state pkg) acc)
                                             acc))))))
                        result)
                    (let ((cover (package-cover-state pkg)))
                      (if (= 1 (in-viewport? (preview-row cover) margin))
                          (cons (cons cover pkg) result)
                          result)))))
          (loop (cdr indices) next)))))

(define (load-nearby-previews!)
  "Load nearby covers or expanded faces, including just-opened disclosures."
  (for-each
   (lambda (pair) (show-preview! (car pair) (cdr pair) #f))
   (nearby-preview-pairs 500)))

(define (update-cover-observer! index visible?)
  "Observe only visible package covers so hidden rows incur zero observer cost."
  (let* ((pkg (vector-ref package-uis index))
         (cover (package-cover-state pkg))
         (row (preview-row cover)))
    (cond
     ((and visible? (not (package-cover-observed? pkg)))
      (set-package-cover-observed! pkg #t)
      (observe!
       row
       (procedure->external
        (lambda (intersecting)
          (when (and (= intersecting 1) (pair? chosen-languages)
                     (= 1 (in-viewport? row 500)))
            (show-preview! cover pkg #f))))))
     ((and (not visible?) (package-cover-observed? pkg))
      (set-package-cover-observed! pkg #f)
      (unobserve! row)))))

(define (schedule-filter-update! save?)
  "Paint a loading state before applying only the newest filter selection."
  (sync-filters! save?)
  (set! change-generation (+ 1 change-generation))
  (set! change-applied? #f)
  (set! finishing-change? #f)
  (set! waiting-previews '())
  (set-attribute! (element-by-id "preview-content") "aria-busy" "true")
  (set-inert! (element-by-id "preview-content") 1)
  (set-hidden! (element-by-id "preview-loading") 0)
  (let ((generation change-generation))
    (after-paint!
     (procedure->external
      (lambda ()
        (when (= generation change-generation)
          (set! chosen-languages
                (apply-filters! language-labels update-cover-observer!))
          (resize-previews!)
          (set! waiting-previews (map car (nearby-preview-pairs 0)))
          (load-nearby-previews!)
          (set! change-applied? #t)
          (finish-change!)))))))

(define (copy-package! button)
  "Copy the exact package attribute and expose success or actionable failure."
  (let ((name (element-attribute button "data-copy"))
        (status (element-by-id "status")))
    (set-disabled! button 1)
    (copy-text!
     name
     (procedure->external
      (lambda ()
        (set-disabled! button 0)
        (set-attribute! button "data-copied" "true")
        (set-attribute! button "title" "已复制")
        (set-text! status "")
        (set-hidden! status 1)
        (set-text! (element-by-id "copy-status") (string-append "已复制 " name))))
     (procedure->external
      (lambda ()
        (set-disabled! button 0)
        (set-attribute! button "data-copied" "false")
        (set-attribute! button "title" "复制完整包名")
        (set-text! (element-by-id "copy-status") "复制失败，请选择包名后手动复制。")
        (set-text! status "复制失败，请选择包名后手动复制。")
        (set-hidden! status 0))))))

(define (handle-retry-click! button)
  "Dispatch a delegated retry click for a preview slot or lazy detail section."
  (let ((pkg-idx (string->number (element-attribute button "data-pkg-idx"))))
    (when (and (exact-integer? pkg-idx)
               (>= pkg-idx 0)
               (< pkg-idx (vector-length package-uis)))
      (let ((pkg (vector-ref package-uis pkg-idx))
            (kind (element-attribute button "data-retry-kind")))
        (cond
         ((string=? kind "face-list") (load-face-list! pkg))
         ((string=? kind "package-info") (load-package-info! pkg))
         (else
          (let ((face-raw (element-attribute button "data-face-idx")))
            (if (string=? face-raw "cover")
                (show-preview! (package-cover-state pkg) pkg #t)
                (let ((face-idx (string->number face-raw))
                      (states (package-face-states pkg)))
                  (when (and states
                             (exact-integer? face-idx)
                             (>= face-idx 0)
                             (< face-idx (vector-length states)))
                    (show-preview! (vector-ref states face-idx) pkg #t)))))))))))

(define (main)
  "Initialize once, preserving native links and disclosures on failure."
  (set! language-labels
        (json-parse (element-text (element-by-id "language-labels"))))
  (let* ((samples-node (element-by-id "sample-texts"))
         (configured (element-attribute samples-node "data-image-base")))
    (set! sample-texts (json-parse (element-text samples-node)))
    (unless (string-null? configured)
      (set! image-base configured)))
  (let* ((rows (nodes "#packages > article"))
         (count (length rows))
         (uis (make-vector count #f)))
    (let loop ((rest rows) (i 0))
      (unless (null? rest)
        (let* ((row (car rest))
               (cover (element-query row ".cover-preview"))
               (slot (element-query cover "[data-preview-slot]"))
               (rendered-lang (element-attribute cover "data-rendered-lang"))
               (face-list (element-query row ".face-list"))
               (face-body (element-query face-list ".face-list-body"))
               (info-details (element-query row ".package-info"))
               (info-body (element-query info-details ".package-info-body"))
               (cover-state
                (make-preview-state i #f cover slot #f #f rendered-lang
                                    0 #f #f '())))
          (set-attribute! face-list "data-pkg-idx" (number->string i))
          (set-attribute! info-details "data-pkg-idx" (number->string i))
          (vector-set!
           uis i
           (make-package-ui i row (element-attribute row "data-package-url")
                            cover-state #f face-list face-body #f #f #f
                            info-details info-body #f #f)))
        (loop (cdr rest) (+ i 1))))
    (set! package-uis uis))
  (initialize-filters! language-labels schedule-filter-update!)
  (let ((packages-el (element-by-id "packages")))
    (listen-click-target! packages-el "[data-copy]" copy-package!)
    (listen-click-target! packages-el "[data-preview-retry]" handle-retry-click!)
    (listen-toggle-target!
     packages-el ".face-list"
     (lambda (details)
       (let ((idx (string->number (element-attribute details "data-pkg-idx"))))
         (when (and (exact-integer? idx)
                    (>= idx 0)
                    (< idx (vector-length package-uis)))
           (let ((pkg (vector-ref package-uis idx)))
             (if (= 1 (details-open? details))
                 (load-face-list! pkg)
                 (load-nearby-previews!)))))))
    (listen-toggle-target!
     packages-el ".package-info"
     (lambda (details)
       (let ((idx (string->number (element-attribute details "data-pkg-idx"))))
         (when (and (exact-integer? idx)
                    (>= idx 0)
                    (< idx (vector-length package-uis))
                    (= 1 (details-open? details)))
           (load-package-info! (vector-ref package-uis idx)))))))
  (for-each
   (lambda (button)
     (listen!
      button
      "click"
      (lambda ()
        (let* ((open? (string=?
                       (element-attribute button "aria-expanded")
                       "false"))
               (extra (element-by-id
                       (element-attribute button "aria-controls"))))
          (set-hidden! extra (if open? 0 1))
          (set-attribute! button "aria-expanded" (if open? "true" "false"))
          (set-text! (element-query button "span") (if open? "收起" "展开"))))))
   (nodes "[data-facet-toggle]"))
  (listen! (element-by-id "query") "input"
           (lambda () (schedule-filter-update! #f)))
  (listen! (element-by-id "query") "change" save-filters!)
  (listen! (element-by-id "size") "input" resize-previews!)
  (listen! (element-by-id "size") "change" save-filters!)
  (for-each
   (lambda (id)
     (listen! (element-by-id id) "change"
              (lambda () (schedule-filter-update! #t))))
   '("embedding" "sort"))
  (listen!
   (element-by-id "reset-filters")
   "click"
   (lambda () (restore-filters! #t) (schedule-filter-update! #t)))
  (listen!
   (element-by-id "sidebar-toggle")
   "click"
   (lambda ()
     (let* ((button (element-by-id "sidebar-toggle"))
            (value (if (string=?
                        (element-attribute button "aria-expanded")
                        "true")
                       "false"
                       "true")))
       (set-attribute! button "aria-expanded" value)
       (set-attribute! (element-by-id "sidebar") "data-open" value))))
  (on-history!
   (procedure->external
    (lambda () (restore-filters! #f) (schedule-filter-update! #f))))
  (for-each
   (lambda (control) (set-disabled! control 0))
   (nodes "[data-interactive]"))
  (set-hidden! (element-by-id "status") 1)
  (on-presentation-ready!
   (procedure->external
    (lambda ()
      (for-each
       (lambda (option)
         (let ((label (element-query option "span")))
           (observe-size!
            option (procedure->external
                    (lambda () (fit-option-label! label))))))
       (nodes ".facet-chip, .check-option"))
      (set! presentation-ready? #t)
      (finish-change!))))
  (let loop ((i 0))
    (when (< i (vector-length package-uis))
      (let ((pkg (vector-ref package-uis i)))
        (when (= 1 (details-open? (package-face-list pkg)))
          (load-face-list! pkg))
        (when (= 1 (details-open? (package-info-details pkg)))
          (load-package-info! pkg)))
      (loop (+ i 1))))
  (schedule-filter-update! #f))

(main)
