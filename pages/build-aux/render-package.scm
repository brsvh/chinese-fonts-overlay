(use-modules (chinese-fonts-overlay pages preview images)
             (chinese-fonts-overlay pages util)
             (ice-9 match))

(catch #t
       (lambda ()
         (match (cdr (command-line))
           ((spec-file output-directory)
            (render-preview-batch (read-json spec-file) output-directory))
           (_ (error "Usage: render-package.scm SPEC-JSON OUTPUT-DIR"))))
       (lambda (key . args)
         (print-exception (current-error-port) #f key args)
         (exit 1)))
