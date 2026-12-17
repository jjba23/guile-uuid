;;; timestamps.scm -- Test the timestamps module of guile-uuid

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

;; This file tests (uuid timestamps) with a sample input found in
;; RFC 9562.  It required some conversion, but the results were
;; verified correct in multiple ways before commitment.

;;; Code:

(use-modules (rnrs bytevectors)
             (srfi srfi-64)
             (uuid timestamps))

(test-begin "timestamps-test")

(define %test-100ns-ts 138648505420000000)

(test-eqv %test-100ns-ts (gregorian-ts->100ns (guile-ts->gregorian %test-unix-ts)))

(test-end "timestamps-test")
