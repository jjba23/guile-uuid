;;; utils.scm -- Utility functons for UUID generation and manipulation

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

;; Utilities for manipulating and inspecting UUIDs.
;;
;; This module implements UUID utlity functions, including formatting,
;; parsing, and comparison.

;;; Code:

(define-module (uuid utils)
  #:export (uuid->string
            string->uuid
            uuid->bytevector
            bytevector->uuid
            uuid-variant
            uuid-version
            uuid=?
            uuid<?)
  #:re-export (+uuid-variant-ncs+
               +uuid-variant-msft+
               +uuid-variant-rfc9562+
               +uuid-variant-reserved+)
  #:use-module (uuid constants)
  #:use-module (rnrs bytevectors)
  #:use-module (ice-9 format))

(define (coerce-uuid uuid)
  (cond
   ((string? uuid) (or (string->uuid uuid) (error "Argument must be a UUID")))
   ((and (bytevector? uuid) (= (bytevector-length uuid) 16)) (bytevector->uuid uuid))
   ;; If we had a UUID type, it would go here.
   (else (error "Argument must be a UUID"))))

(define (uuid->string uuid)
  "Format a UUID in the usual hex-and-dash string format described in
RFC 9562.  Hex digits will be generated in lowercase."
  (format #f "~8,'0x-~4,'0x-~4,'0x-~4,'0x-~12,'0x"
          (bytevector-u32-ref uuid 0 (endianness big))
          (bytevector-u16-ref uuid 4 (endianness big))
          (bytevector-u16-ref uuid 6 (endianness big))
          (bytevector-u16-ref uuid 8 (endianness big))
          (logand (bytevector-u64-ref uuid 8 (endianness big))
                  #x0000ffffffffffff)))

(define (string->uuid uuid)
  "Parse a hex-and-dashes UUID representation out of a string and return
its binary value.  If the provided object is not a UUID, returns #f."
  (define (parse-hex-digit c)
    (cond
     ((and (char>=? c #\0) (char<=? c #\9))
      (- (char->integer c) (char->integer #\0)))
     ((and (char-ci>=? c #\a) (char-ci<=? c #\f))
      (+ 10 (- (char->integer (char-downcase c)) (char->integer #\a))))
     (else #f)))
  (define (parse-hex-byte s off)
    (let ((n1 (parse-hex-digit (string-ref s off)))
          (n2 (parse-hex-digit (string-ref s (1+ off)))))
      (and n1 n2 (logior (ash n1 4) n2))))
  (let ((+uuidlen+ 36))
    (if (and (string? uuid) (= (string-length uuid) +uuidlen+)
             (char=? #\- (string-ref uuid 8) (string-ref uuid 13) (string-ref uuid 18) (string-ref uuid 23)))
        (let loop ((offset 0)
                   (valid 0)
                   (bytes '()))
          (cond
           ;; We have reached the end of the string
           ((= offset +uuidlen+)
            ;; Ensure that we have 16 valid bytes
            (and (= valid 16)
                 (bytevector->uuid (u8-list->bytevector (reverse! bytes)))))
           ;; Skip -
           ((char=? (string-ref uuid offset) #\-)
            (loop (1+ offset) valid bytes))
           ;; Check that there are sufficient remaining characters to
           ;; parse a hex byte
           ((<= offset (- +uuidlen+ 2))
            (let ((byte (parse-hex-byte uuid offset)))
              ;; If the byte parses, iterate
              (and byte
                   (loop (+ offset 2) (1+ valid) (cons byte bytes)))))
           ;; Bad UUID
           (else #f)))
        ;; uid type or length wrong, misplaced -s
        #f)))

(define (uuid->bytevector uuid)
  "Return the bytevector of a binary UUID.  The value returned by this
function must never be modified.

In the current implementation, this is simply the identity function, but
future versions may define UUIDs with a more complex type."
  uuid)

(define (bytevector->uuid uuid)
  "Return a binary UUID for the given bytevector, which must be exactly
16 bytes.  The argument passed to this function must never be modified.

In the current implementation, this is simply the identity function,
 but future versions may define UUIDs with a more complex type."
  uuid)

(define (uuid-variant uuid)
  "Return the UUID variant of the given UUID in string or binary format
as one of the variant constants from (uuid constants)."
  (let* ((uuid (coerce-uuid uuid))
         (variant-bits (logand (ash (bytevector-u8-ref uuid 8) -4) #xf)))
    (cond
     ((= (logand variant-bits +uuid-variant-mask-ncs+) +uuid-variant-ncs+)
      +uuid-variant-ncs+)
     ((= (logand variant-bits +uuid-variant-mask-rfc9562+) +uuid-variant-rfc9562+)
      +uuid-variant-rfc9562+)
     ((= (logand variant-bits +uuid-variant-mask-msft+) +uuid-variant-msft+)
      +uuid-variant-msft+)
     ;; If it's none of the above, it must be reserved
     (else +uuid-variant-reserved+))))

(define (uuid-version uuid)
  "Return the UUID version of the given UUID in string or binary format
as an integer.  Valid only for RFC 9562 variant UUIDs, the return value
is unpredicatable for all variants."
  (logand (ash (bytevector-u8-ref (coerce-uuid uuid) 6) -4) #xf))

(define (uuid=? u1 u2)
  "Compare two UUIDs for equality.  UUIDs may be in either binary form
or string representation.  Strings will be converted to binary form for
comparison."
  (let ((u1 (coerce-uuid u1))
        (u2 (coerce-uuid u2)))
    (bytevector=? u1 u2)))

(define (uuid<? u1 . rest)
  "Compare u1 to u2, returning #t if u1 collates before u2 in big-endian
128-bit unsigned integer comparison, or #f otherwise."
  (if (null? rest)
      #t
      (let ((u1 (coerce-uuid u1))
            (u2 (coerce-uuid (car rest))))
        (let compare ((i 0))
          (if (< i 4)
              (let ((x1 (bytevector-u32-ref u1 (* i 4) (endianness big)))
                    (x2 (bytevector-u32-ref u2 (* i 4) (endianness big))))
                (cond
                 ((= x1 x2) (compare (1+ i)))
                 ((< x1 x2) (apply uuid<? rest))
                 (else #f)))
              #f)))))
