;;; utils.scm -- Test the utilities module of guile-uuid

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

;; This file tests (uuid utils) by loading the module and then running
;; tests against it.

;;; Code:

(use-modules (rnrs bytevectors)
             (srfi srfi-64)
             (uuid well-known)
             (uuid utils))

(test-begin "utils-test")

;; Check that the nil and max definitions match their variants as
;; defined in RFC 9562
(test-equal +uuid-variant-ncs+ (uuid-variant +uuid-nil+))
(test-equal +uuid-variant-reserved+ (uuid-variant +uuid-max+))

;; A version 1 variant RFC 9562 UUID with all zero timestamp,
;; clock_seq, and node fields for simple testing, and its string
;; equivalent
(define %nil-variant8-version1-uuid (bytevector->uuid
                                     (u8-list->bytevector '(0 0 0 0 0 0 #x10 0 #x80 0 0 0 0 0 0 0))))
(define %nil-variant8-version1-str "00000000-0000-1000-8000-000000000000")

;; Check the variant and version of the above example
(test-equal +uuid-variant-rfc9562+ (uuid-variant %nil-variant8-version1-uuid))
(test-eqv 1 (uuid-version %nil-variant8-version1-uuid))

;; Check that uuid->string works for nil and max
(test-equal "00000000-0000-0000-0000-000000000000" (uuid->string +uuid-nil+))
(test-equal "ffffffff-ffff-ffff-ffff-ffffffffffff" (uuid->string +uuid-max+))

;; Check that string->uuid works for nil and max
(test-assert (bytevector=? (string->uuid "00000000-0000-0000-0000-000000000000") +uuid-nil+))
(test-assert (bytevector=? (string->uuid "ffffffff-ffff-ffff-ffff-ffffffffffff") +uuid-max+))

;; check string->uuid against some potentially-problematic inputs
(test-assert (not (string->uuid "")))
(test-assert (not (string->uuid "00000000000000000000000000000000")))
(test-assert (not (string->uuid "--------------------------------")))
;; control
(test-assert (string->uuid "00000000-0000-0000-0000-000000000000"))
(test-assert (not (string->uuid "00000000-0000-0000-000000000000-0000")))
(test-assert (not (string->uuid "------------------------------------")))
(test-assert (not (string->uuid "-----------------------------------0")))
(test-assert (not (string->uuid "0-----------------------------------")))
(test-assert (not (string->uuid "00000000-0000-0000-0000-00000000000g")))

(test-equal %nil-variant8-version1-str (uuid->string %nil-variant8-version1-uuid))
(test-assert (bytevector=? (uuid->bytevector (string->uuid %nil-variant8-version1-str))
                           (uuid->bytevector %nil-variant8-version1-uuid)))

(let loop ((l '("00000000-0000-4000-8000-000000000000"
                "00000000-0000-4000-9000-000000000000"
                "00000000-0000-4000-A000-000000000000"
                "00000000-0000-4000-B000-000000000000")))
  (when (not (null? l))
    (let ((uuid (car l)))
      (test-equal +uuid-variant-rfc9562+ (uuid-variant uuid))
      (test-eqv 4 (uuid-version uuid))
      (loop (cdr l)))))

(test-assert (uuid=? (string->uuid %nil-variant8-version1-str)
                     %nil-variant8-version1-str))

(test-assert (uuid<? +uuid-nil+ +uuid-max+))
(test-assert (uuid<? +uuid-nil+ +uuid-namespace-dns+ +uuid-namespace-url+
                     +uuid-namespace-oid+ +uuid-namespace-x500+ +uuid-max+))
(test-assert (uuid<? (bytevector->uuid (u8-list->bytevector '(0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 1)))
                     (bytevector->uuid (u8-list->bytevector '(0 0 0 0 0 0 0 0 0 0 0 0 0 0 1 0)))))

(test-end "utils-test")
