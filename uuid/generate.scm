;;; generate.scm -- RFC 9562 UUID generation for guile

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

;; An RFC 9562 <https://tools.ietf.org/html/rfc9562> UUID generator.
;;
;; This module implements UUID generation for versions 1 and 3-8 from
;; RFC 9562.  Binary UUIDs are represented as simple 16-byte bytevectors.

;;; Code:

(define-module (uuid generate)
  #:export (uuidv1
            uuidv3
            uuidv4
            uuidv5
            uuidv6
            uuidv7
            uuidv8
            generate-uuid
            generate-string-uuid)
  #:use-module (uuid utils)
  #:use-module (uuid constants)
  #:use-module (uuid timestamps)
  #:use-module (rnrs bytevectors)
  #:use-module (gcrypt random)
  #:use-module (gcrypt hash))

;;; Value-less symbols

;; These symbols need no definition, they are used to select a UUID
;; version at generation time.

;; UUID version 1
(define uuidv1)
;; UUID version 3
(define uuidv3)
;; UUID version 4
(define uuidv4)
;; UUID version 5
(define uuidv5)
;; UUID version 6
(define uuidv6)
;; UUID version 7
(define uuidv7)
;; UUID version 8
(define uuidv8)

;; Makes only RFC 9562 UUIDs, with the variant set to #b10 and the lower
;; two bits pulled from field b
;;
;; Builds this:
;;  0                   1                   2                   3
;;  0 1 2 3 4 5 6 7 8 9 0 1 2 3 4 5 6 7 8 9 0 1 2 3 4 5 6 7 8 9 0 1
;; +-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
;; |                              a                                |
;; +-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
;; |               a               |  ver  |          b            |
;; +-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
;; |var|                          c                                |
;; +-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
;; |                              c                                |
;; +-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
(define (make-uuid version a b c)
  "Builds a UUID out of the three values a, b, and c, all of which must
be integers.  The lower-order bits of each value are used, drawing 48 bits
from a, 12 bits from b, and 62 bits from c.  All fields are stored in
big-endian byte order."
  (let ((bytes (make-bytevector 16)))
    (bytevector-u32-set! bytes 0 (logand (ash a -16) #xffffffff) (endianness big))
    (bytevector-u16-set! bytes 4 (logand a #xffff) (endianness big))
    (bytevector-u16-set! bytes 6 (logior (ash version 12)
                                         (logand b #x0fff))
                         (endianness big))
    (bytevector-u64-set! bytes 8 (logior (ash +uuid-variant-rfc9562+ 60)
                                         (logand c #x3fffffffffffffff))
                         (endianness big))
    (bytevector->uuid bytes)))

(define (make-bv-uuid version bv)
  "Build a UUID out of a bytevector according to the rules for UUID
versions 3 and 4 from RFC 9562; essentially, just overwrite the version
and variant fields in the provided bytevector, which must be at least
128 bits long."
  (let ((ab (bytevector-u64-ref bv 0 (endianness big)))
        (c (bytevector-u64-ref bv 8 (endianness big))))
    ;; depend on the fact that make-uuid masks its a and b arguments
    (make-uuid version (ash ab -16) ab c)))

(define* (generate-uuid-v1 #:optional (timestamp (gettimeofday)) (rd (gen-random-bv 8)))
  "Generate a version 1 UUID with the provided and randomness from
`timestamp' and `rd', respectively.  The timestamp must be in (s . us)
format relative to the Unix epoch as returned from (gettimeofday), and
defaults to the current time.  The randomness defaults to libgcrypt
randomness.  RFC 9562 suggests using v6 UUIDs in any new applications,
instead of v1."
  (let ((ts (gregorian-ts->100ns (guile-ts->gregorian timestamp)))
        (bytes (make-bytevector 16)))
    ;; We don't use make-uuid here, because it assumes the fields are
    ;; in big-endian order, but UUID v6 is a little bit inside-out.
    (bytevector-u32-set! bytes 0 (logand ts #xffffffff) (endianness big))
    (bytevector-u16-set! bytes 4 (logand (ash ts -32) #xffff) (endianness big))
    (bytevector-u16-set! bytes 6 (logior (ash +uuid-version-1+ 12)
                                         (logand (ash ts -48) #x0fff))
                         (endianness big))
    (bytevector-u8-set! bytes 8 (logior (ash +uuid-variant-rfc9562+ 4)
                                        (bytevector-u8-ref rd 0)))
    (bytevector-copy! rd 1 bytes 9 7)
    (bytevector->uuid bytes)))

(define* (generate-uuid-v3 #:optional (name (make-bytevector 0)))
  "Generate a version 3 UUID with the provided name, which must be a
bytevector."
  (make-bv-uuid +uuid-version-3+ (bytevector-hash name (lookup-hash-algorithm 'md5))))

(define* (generate-uuid-v4 #:optional (rd (gen-random-bv 16)))
  "Generate a version 4 UUID with the provided randomness `rd' (defaults
to libgcrypt randomness)."
  (make-bv-uuid +uuid-version-4+ rd))

(define* (generate-uuid-v5 #:optional (name (make-bytevector 0)))
  "Generate a version 3 UUID with the provided name, which must be a
bytevector."
  ;; This depends on the fact that make-bv-uuid discards the rightmost
  ;; bits of the provided bytevector if it is > 128 bits long.
  (make-bv-uuid +uuid-version-5+ (bytevector-hash name (lookup-hash-algorithm 'sha1))))

(define* (generate-uuid-v6 #:optional (timestamp (gettimeofday)) (rd (gen-random-bv 8)))
  "Generate a version 6 UUID with the provided and randomness from
`timestamp' and `rd', respectively.  The timestamp must be in (s . us)
format relative to the Unix epoch as returned from (gettimeofday), and
defaults to the current time.  The randomness defaults to libgcrypt
randomness."
  (let ((ts (gregorian-ts->100ns (guile-ts->gregorian timestamp))))
    ;; This depends on make-uuid doing appropriate masking of its
    ;; arguments to discard unnecessary bits.
    (make-uuid +uuid-version-6+
               (ash ts -12)             ; make-uuid will mask its
               ts                       ; a and b arguments
               (bytevector-u64-ref rd 0 (endianness big)))))

(define* (generate-uuid-v7 #:optional (timestamp (gettimeofday)) (rd (gen-random-bv 10)))
  "Generate a version 7 UUID with the provided and randomness from
`timestamp' and `rd', respectively.  The timestamp must be in (s . us)
format as returned from (gettimeofday), and defaults to the current
time.  The randomness defaults to libgcrypt randomness."
  (let ((ts (guile-ts->ms timestamp)))
    (make-uuid +uuid-version-7+
               ts
               (bytevector-u16-ref rd 0 (endianness big))
               (bytevector-u64-ref rd 2 (endianness big)))))

(define (generate-uuid-v8 a b c)
  "Generate a version 8 UUID using the custom values a, b, and c as
described in RFC 9562.  The lowest-order bits of each integer argument
will be used; 48 bits from a, 12 bits from b, and 62 bits from c."
  (make-uuid +uuid-version-8+ a b c))

(define* (generate-uuid #:optional (type 'uuidv4) #:rest args)
  "Generate an RFC 9562 UUID in binary format, defaulting to Version 4.
The optional `type' argument is a symbol used to select a different
UUID version; valid symbols are 'uuidv1, 'uuidv3, 'uuidv4, 'uuidv5,
'uuidv6, 'uuidv7, and 'uuidv8.  Each generator accepts additional (sometimes
optional) arguments, as described.

uuidv1: (Optional) Unix epoch timestamp and 8 bytes of randomness in a
        RNRS bytevector.  The timestamp should be of the (s . us) format
        returned by (gettimeofday), and defaults to the current time.
        The randomness defaults to 8 bytes of libgcrypt-generated
        randomness.

uuidv3: A name stored in a RNRS bytevector.

uuidv4: (Optional) 16 bytes of randomness in a RNRS bytevector.  The
        randomness defaults to 16 bytes of libgcryt-generated
        randomness.

uuidv5: A name stored in a RNRS bytevector.

uuidv6: (Optional) Arguments are the same as UUID version 1.

uuidv7: (Optional) Arguments are the same as UUID version 1, except that
        10 bytes of randomness are required.

uuidv8: Three integer values corresponding to a, b, and c from RFC
        9562.  They will be combined using 48 bits from a, 12 bits
        from b, and 62 bits from c.  All fields will be stored in
        big-endian byte order."
  (case type
    ((uuidv1) (apply generate-uuid-v1 args))
    ((uuidv3) (if (= (length args) 1)
                  (generate-uuid-v3 (car args))
                  (error "UUID version 3 requires a bytevector name value")))
    ((uuidv4) (apply generate-uuid-v4 args))
    ((uuidv5) (if (= (length args) 1)
                  (generate-uuid-v5 (car args))
                  (error "UUID version 5 requires a bytevector name value")))
    ((uuidv6) (apply generate-uuid-v6 args))
    ((uuidv7) (apply generate-uuid-v7 args))
    ((uuidv8) (if (= (length args) 3)
                  (apply generate-uuid-v8 args)
                  (error "UUID version 8 requires three integer values")))
    (else (error "Must specify a valid UUID type."))))

(define* (generate-string-uuid #:optional (type 'uuidv4) #:rest args)
  "Generate a UUID formatted as a hex-and-dash string.  Arguments are the
same as `generate-uuid`."
  (uuid->string (apply generate-uuid (cons type args))))

;;; rfc9562.scm ends here
