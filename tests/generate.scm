;;; generate.scm -- Test UUID generation in guile-uuid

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

;; This file tests (uuid generate) against those test vectors available
;; in RFC 9562.

;;; Code:

(use-modules (rnrs bytevectors)
             (srfi srfi-64)
             (uuid utils)
             (uuid well-known)
             (uuid generate))

(test-begin "generate-test")

(test-assert (bytevector=? (uuid->bytevector
                            (generate-uuid 'uuidv1 %test-unix-ts
                                           (u8-list->bytevector '(#x33 #xc8 #x9f #x6b #xde #xce #xd8 #x46))))
                           (u8-list->bytevector '(#xc2 #x32 #xab #x00 #x94 #x14 #x11 #xec #xb3 #xc8 #x9f #x6b #xde #xce #xd8 #x46))))
(test-equal (string-downcase "C232AB00-9414-11EC-B3C8-9F6BDECED846")
  (generate-string-uuid 'uuidv1 %test-unix-ts
                        (u8-list->bytevector '(#x33 #xc8 #x9f #x6b #xde #xce #xd8 #x46))))

(define %test-example-name
  (let ((bv (make-bytevector 31)))
    (bytevector-copy! (uuid->bytevector +uuid-namespace-dns+) 0 bv 0 16)
    (bytevector-copy! (u8-list->bytevector (map char->integer (string->list "www.example.com"))) 0 bv 16 15)
    bv))

(test-equal (string-downcase "5df41881-3aed-3515-88a7-2f4a814cf09e")
  (generate-string-uuid 'uuidv3 %test-example-name))

(test-equal "919108f7-52d1-4320-9bac-f847db4148a8"
  (generate-string-uuid 'uuidv4 (u8-list->bytevector '(#x91 #x91 #x08 #xf7 #x52 #xd1 #x33 #x20
                                                            #x5b #xac #xf8 #x47 #xdb #x41 #x48 #xa8))))

(test-equal "2ed6657d-e927-568b-95e1-2665a8aea6a2"
  (generate-string-uuid 'uuidv5 %test-example-name))

(test-equal (string-downcase "1EC9414C-232A-6B00-B3C8-9F6BDECED846")
  (generate-string-uuid 'uuidv6 %test-unix-ts
                        (u8-list->bytevector '(#x33 #xc8 #x9f #x6b #xde #xce #xd8 #x46))))

(test-equal (string-downcase "017F22E2-79B0-7CC3-98C4-DC0C0C07398F")
  (generate-string-uuid 'uuidv7 %test-unix-ts
                        (u8-list->bytevector '(#x0c #xc3 #x18 #xC4 #xDC #x0C #x0C #x07 #x39 #x8F))))

(test-equal (string-downcase "2489E9AD-2EE2-8E00-8EC9-32D5F69181C0")
  (generate-string-uuid 'uuidv8 #x2489E9AD2EE2 #xE00 #x0EC932D5F69181C0))

(test-end "generate-test")

