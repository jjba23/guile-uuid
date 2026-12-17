;;; version.scm -- UUID library version number

;; Copyright 2025 Ethan Blanton <elb@lostbits.net>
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

(define-module (uuid version)
  #:export (+guile-uuid-version+))

;;; Constants

;; The version of the guile-uuid library
(define +guile-uuid-version+ "0.9.1")
