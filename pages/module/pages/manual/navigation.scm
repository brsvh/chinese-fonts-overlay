(define-module (chinese-fonts-overlay pages manual navigation)
  #:use-module (chinese-fonts-overlay pages util)
  #:use-module (ice-9 regex)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-11)
  #:export (manual-navigation internal-links manual-package-links))

(define (internal-links file)
  "Read Texinfo's tab-separated internal link report from FILE."
  (filter-map
   (lambda (line)
     (let ((fields (string-split line #\tab)))
       (and (= 3 (length fields)) fields)))
   (string-split (read-text file) #\newline)))

(define (section-tree entries depth)
  "Return a tree at DEPTH and the unconsumed section ENTRIES as two values."
  (let loop ((rest entries) (result '()))
    (if (or (null? rest) (< (caar rest) depth))
        (values (reverse result) rest)
        (let ((entry (car rest)))
          (unless (= (car entry) depth)
            (error "Skipped a manual heading level" entry))
          (let-values (((children remaining)
                        (section-tree (cdr rest) (+ depth 1))))
            (loop remaining
                  (cons `(("href" . ,(cadr entry))
                          ("label" . ,(caddr entry))
                          ("children" . ,(list->vector children))) result)))))))

(define (manual-navigation file)
  "Derive the complete heading hierarchy from Texinfo's own FILE report."
  (let ((sections
         (filter-map
          (lambda (row)
            (and (equal? (cadr row) "section")
                 (let ((match
                           (string-match
                            (string-append
                             "^(top|chapter|unnumbered|section|subsection) "
                             "([0-9.]+ )?(.*)$")
                            (caddr row))))
                   (and match
                        (list (cond ((equal? (match:substring match 1)
                                             "section") 1)
                                    ((equal? (match:substring match 1)
                                             "subsection") 2)
                                    (else 0))
                              (car row) (match:substring match 3))))))
          (internal-links file))))
    (let-values (((tree remaining) (section-tree sections 0)))
      (unless (null? remaining)
        (error "Incomplete manual navigation" remaining))
      (list->vector tree))))

(define (manual-package-links directory)
  "Map each package attribute in DIRECTORY to its relative manual/<href> URL."
  (let* ((links (internal-links (string-append directory "/links.tsv")))
         (reference (read-json (string-append directory "/reference.json")))
         (node-hrefs (make-hash-table))
         (result (make-hash-table)))
    (for-each
     (lambda (row)
       (when (equal? (cadr row) "node")
         (hash-set! node-hrefs (caddr row) (car row))))
     links)
    (for-each
     (lambda (package)
       (let* ((attribute (jref package "attribute"))
              (node (jref package "node"))
              (href (hash-ref node-hrefs node)))
         (unless href
           (error "Missing manual node link for package" attribute node))
         (hash-set! result attribute (string-append "manual/" href))))
     (jarray (jref reference "packages")))
    result))
