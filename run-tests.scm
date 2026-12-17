;;; run-tests.scm -- Driver for running local tests

;; Copyright 2024 Ethan Blanton <elb@lostbits.net>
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

;; This file contains appropriate load statements to run the test suite
;; in tests/ without installing guile-uuid, or to test the local copy of
;; guile-uuid with an installed version already present.  It just
;; stupidly loads scheme files relative to the current directory and then
;; fires off the tests.

;;; Code:

(load "uuid/constants.scm")
(load "uuid/timestamps.scm")
(load "uuid/utils.scm")
(load "uuid/well-known.scm")
(load "uuid/generate.scm")

(load "tests/constants.scm")
(load "tests/utils.scm")
(load "tests/timestamps.scm")
(load "tests/generate.scm")
