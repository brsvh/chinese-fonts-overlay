(define-module (chinese-fonts-overlay pages preview inputs)
  #:use-module (chinese-fonts-overlay pages build inputs)
  #:use-module (chinese-fonts-overlay pages util)
  #:use-module (ice-9 textual-ports)
  #:use-module (json)
  #:use-module (srfi srfi-1)
  #:export (prepare-inputs))

(define log-tail-lines
  ;; Lines of the Nix log shown when building inputs fails.
  100)

(define (log-tail file count)
  "Return the last COUNT lines of FILE, substituting undecodable bytes."
  (let* ((text (call-with-input-file file
                 (lambda (port)
                   (set-port-encoding! port "UTF-8")
                   (set-port-conversion-strategy! port 'substitute)
                   (get-string-all port))))
         (lines (string-split (string-trim-right text #\newline) #\newline)))
    (take-right lines (min count (length lines)))))

(define (capture-logged log . args)
  "Capture stdout from ARGS, writing their stderr to the file LOG.

Large Nix logs can stall the CI effect terminal, so they stay in LOG.  On
failure, print LOG's last lines to the current error port and re-raise."
  (let ((port (open-output-file log)))
    (with-exception-handler
        (lambda (exception)
          (let ((error-port (current-error-port))
                (lines (log-tail log log-tail-lines)))
            (format error-port "Last ~a lines of ~a:~%" (length lines) log)
            (for-each (lambda (line)
                        (display line error-port)
                        (newline error-port))
                      lines))
          (raise-exception exception))
      (lambda ()
        (dynamic-wind
          (const #t)
          (lambda ()
            (with-error-to-port port (lambda () (apply capture args))))
          (lambda () (close-port port))))
      #:unwind? #t)))

(define (prepare-inputs root destination)
  "Refresh catalog and private font inputs from ROOT when sources change."
  (let* ((selection (sort (delete-duplicates
                          (string-tokenize (or (getenv "PACKAGES") "")))
                         string<?))
         (files (append (catalog-input-files root)
                        (map (lambda (name) (in-vicinity root name))
                             '("pages/module/pages/preview/inputs.scm"
                               "pages/etc/inputs.nix"
                               "pages/build-aux/inputs.scm"))))
         (digest (fingerprint files selection))
         (stamp (string-append destination "/source.sha256"))
         (catalog (string-append destination "/catalog.json"))
         (font-inputs (string-append destination "/fonts.json"))
         (log (string-append destination "/nix-build.log")))
    (define (input-state)
      (fingerprint (list catalog font-inputs) digest))
    (unless (and (file-exists? stamp) (file-exists? catalog)
                 (file-exists? font-inputs)
                 (string=? (input-state) (read-text stamp))
                 (every (lambda (entry)
                          (file-exists? (jref (cdr entry) "renderPath")))
                        (read-json font-inputs)))
      (mkdir-p destination)
      (let* ((path
              (string-trim-both
               (capture-logged
                log
                "env" "--" (string-append "FONT_PAGES_SOURCE_ROOT=" root)
                (string-append "FONT_PAGES_PACKAGES="
                               (scm->json-string (list->vector selection)))
                (string-append "FONT_PAGES_SOURCE_FLAKE="
                               (checkout-flake-url root))
                "nix" "build" "--impure" "--no-link" "--print-out-paths"
                "--log-format" "raw"
                "--file" (string-append root "/pages/etc/inputs.nix"))))
             (inputs (read-json path)))
        (atomic-write catalog
                      (lambda (file) (write-json file (jref inputs "catalog"))))
        (atomic-write
         font-inputs
         (lambda (file) (write-json file (jref inputs "fontInputs"))))
        (atomic-write stamp (lambda (file) (write-text file (input-state))))))))
