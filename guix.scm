;;; guix.scm -- Guix package declaration for guile-uuid

;; Copyright 2025 Josep Bigorra <jjbigorra@gmail.com>
;;
;; guile-uuid is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.
;;
;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.
;;
;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:
;;
;;  Testable with `guix build -f guix.scm'

;;; Code:
(use-modules (guix gexp)
             (guix packages)
             (guix git-download)
             (guix)
             ((guix licenses)
              #:prefix license:)
             (gnu packages gnupg)
             (gnu packages guile)
             (guix build-system guile))

(define %source-dir
  (dirname (current-filename)))

(package
  (name "guile-uuid")
  (version "0.9.1")
  (source
   (local-file %source-dir
               #:recursive? #t
               #:select? (git-predicate %source-dir)))
  (arguments
   `(#:phases (modify-phases %standard-phases
                (add-before 'build 'remove-unnecessary-file
                  (lambda _
                    (delete-file "guix.scm")
                    (delete-file "run-tests.scm")
                    (delete-file-recursively "tests"))))))
  (build-system guile-build-system)
  (native-inputs (list guile-3.0))
  (propagated-inputs (list guile-gcrypt))
  (home-page "https://codeberg.org/elb/guile-uuid")
  (synopsis "UUID generation and manipulation library for Guile Scheme")
  (description
   "This package implements RFC 9562 UUIDs, and can generate versions
1 and 3-8 from that specification.  It also provides parsing for UUIDs in
standard hex-and-dash format of any variant and version.
Conversion between binary and hex-and-dash string UUIDs is also included.")
  (license license:gpl3+))

