(use-modules (chinese-fonts-overlay pages build)
             (ice-9 match)
             (chinese-fonts-overlay pages util))

(catch #t
       (lambda ()
         (match (cdr (command-line))
           ((root directory cache catalog fonts revision manual . rest)
            (let ((revision
                   (if (string-null? revision)
                       (string-trim-both
                        (capture "git" "-C" root "rev-parse" "--verify"
                                 "HEAD^{commit}"))
                       revision))
                  (image-base-url
                   (match rest
                     (() "")
                     ((url) url)
                     (_ (error
                         (string-append
                          "Usage: build.scm ROOT BUILD CACHE CATALOG "
                          "FONTS REVISION MANUAL [IMAGE-BASE-URL]"))))))
              (build-site root directory cache catalog fonts revision manual
                          image-base-url)))
           (_ (error
               (string-append "Usage: build.scm ROOT BUILD CACHE CATALOG "
                              "FONTS REVISION MANUAL [IMAGE-BASE-URL]")))))
       (lambda (key . args)
         (print-exception (current-error-port) #f key args)
         (exit 1)))
