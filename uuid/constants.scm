;;; constants.scm -- Constants used in UUID generation and manipulation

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

(define-module (uuid constants)
  #:export (+uuid-version-1+
            +uuid-version-3+
            +uuid-version-4+
            +uuid-version-5+
            +uuid-version-6+
            +uuid-version-7+
            +uuid-version-8+
            +uuid-variant-ncs+
            +uuid-variant-mask-ncs+
            +uuid-variant-rfc9562+
            +uuid-variant-mask-rfc9562+
            +uuid-variant-msft+
            +uuid-variant-mask-msft+
            +uuid-variant-reserved+
            +uuid-variant-mask-reserved+)
  #:use-module (rnrs bytevectors))

;;; Constants

;; UUID versions 1-8 use the actual number as their version number
(define +uuid-version-1+ #b0001)
(define +uuid-version-3+ #b0011)
(define +uuid-version-4+ #b0100)
(define +uuid-version-5+ #b0101)
(define +uuid-version-6+ #b0110)
(define +uuid-version-7+ #b0111)
(define +uuid-version-8+ #b1000)

;; NCS backward-compatible UUIDs have a variant field starting with
;; #b0, and the subsequent bits are undefined in RFC 9562.
(define +uuid-variant-ncs+ #b0000)
(define +uuid-variant-mask-ncs+ #b1000)

;; RFC 9562 UUIDs have a variant field starting with #b10, and the
;; subsetquent two bits are "don't care".
(define +uuid-variant-rfc9562+ #b1000)
(define +uuid-variant-mask-rfc9562+ #b1100)

;; Microsoft backward-compatible UUIDs have a variant field starting
;; with #b110, and the subsequent bits are undefined in RFC 9562.
(define +uuid-variant-msft+ #b1100)
(define +uuid-variant-mask-msft+ #b1110)

;; Variant fields starting with #b111 are reserved for future use.
(define +uuid-variant-reserved+ #b1110)
(define +uuid-variant-mask-reserved+ #b1110)
