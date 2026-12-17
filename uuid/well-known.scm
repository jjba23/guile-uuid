;;; well-known.scm -- Well-known UUIDs defined in RFC 9562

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

;; Well-known UUIDs defined in RFC 9562 <https://tools.ietf.org/html/rfc9562>.

;;; Code:

(define-module (uuid well-known)
  #:export (+uuid-nil+
            +uuid-max+
            +uuid-namespace-dns+
            +uuid-namespace-url+
            +uuid-namespace-oid+
            +uuid-namespace-x500+)
  #:use-module (uuid utils)
  #:use-module (rnrs bytevectors))

;;; Constants

;; The Nil UUID consists of all zeroes (even version and variant)
(define +uuid-nil+ (bytevector->uuid (make-bytevector 16 #x00)))

;; The Max UUID consists of all ones
(define +uuid-max+ (bytevector->uuid (make-bytevector 16 #xff)))

;; The four namespaces defined in RFC 9562
(define +uuid-namespace-dns+ (bytevector->uuid
                              (u8-list->bytevector '(#x6b #xa7 #xb8 #x10 #x9d #xad #x11 #xd1
                                                         #x80 #xb4 #x00 #xc0 #x4f #xd4 #x30 #xc8))))
(define +uuid-namespace-url+ (bytevector->uuid
                              (u8-list->bytevector '(#x6b #xa7 #xb8 #x11 #x9d #xad #x11 #xd1
                                                         #x80 #xb4 #x00 #xc0 #x4f #xd4 #x30 #xc8))))
(define +uuid-namespace-oid+ (bytevector->uuid
                              (u8-list->bytevector '(#x6b #xa7 #xb8 #x12 #x9d #xad #x11 #xd1
                                                         #x80 #xb4 #x00 #xc0 #x4f #xd4 #x30 #xc8))))
(define +uuid-namespace-x500+ (bytevector->uuid
                               (u8-list->bytevector '(#x6b #xa7 #xb8 #x14 #x9d #xad #x11 #xd1
                                                          #x80 #xb4 #x00 #xc0 #x4f #xd4 #x30 #xc8))))
