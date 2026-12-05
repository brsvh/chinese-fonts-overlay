(use-modules (chinese-fonts-overlay pages build)
             (ice-9 match)
             (chinese-fonts-overlay pages util))

(define usage
  (string-append "Usage: build.scm ROOT BUILD CACHE CATALOG FONTS REVISION "
                 "MANUAL [IMAGE-BASE-URL [PREVIEW-STATE [ASSETS-BASE-URL]]]"))

(catch #t
       (lambda ()
         (match (cdr (command-line))
           ((root directory cache catalog fonts revision manual . rest)
            (let ((revision
                   (if (string-null? revision)
                       (string-trim-both
                        (capture "git" "-C" root "rev-parse" "--verify"
                                 "HEAD^{commit}"))
                       revision)))
              (match rest
                (()
                 (build-site root directory cache catalog fonts revision
                             manual))
                ((url)
                 (build-site root directory cache catalog fonts revision
                             manual url))
                ((url state)
                 (build-site root directory cache catalog fonts revision
                             manual url state))
                ((url state assets-url)
                 (build-site root directory cache catalog fonts revision
                             manual url state assets-url))
                (_ (error usage)))))
           (_ (error usage))))
       (lambda (key . args)
         (print-exception (current-error-port) #f key args)
         (exit 1)))
