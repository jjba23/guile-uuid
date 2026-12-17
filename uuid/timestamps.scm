;;; timestamps.scm -- RFC 9562 timestamp manipulation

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

;; RFC 9562 <https://tools.ietf.org/html/rfc9562> timestamp manipulation.
;;
;; This module implements conversions for timestamps to and from the Unix
;; (s . us) format used by Guile (gettimeofday) and the integer timestamp
;; formats used by RFC 9562.
;;
;; It is not expected that code outside of the guile-uuid package will
;; use this module.

;;; Code:

(define-module (uuid timestamps)
  #:export (guile-ts->gregorian
            guile-ts->ms
            gregorian-ts->100ns))

;;; Constants

;; The offset in seconds between the Unix epoch and the Gregorian epoch
;; (From RFC 9562 Appendix A)
(define %offset-s-unix->gregorian 12219292800)

;;; Timestamps

(define (guile-ts->gregorian ts)
  "Convert the given Guile timestamp as returned by `(gettimeofday)` to
the equivalent timestamp based on the Gregorian Epoch used in UUIDv1 and
UUIDv6."
  (cons (+ (car ts) %offset-s-unix->gregorian) (cdr ts)))

(define (guile-ts->ms ts)
  "Convert the given timestamp in (s. us) form to integral ms."
  (truncate (+ (* (car ts) 1000)
               (/ (cdr ts) 1000))))

(define (gregorian-ts->100ns ts)
  "Convert the Gregorian timestamp in (s . us) form to 100ns intervals since
the timestamp's epoch."
  (truncate (+ (* (car ts) 10000000)
               (* (cdr ts) 10))))
