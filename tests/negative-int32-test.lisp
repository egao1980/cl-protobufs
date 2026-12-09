;;; Copyright 2026 Google LLC
;;;
;;; Use of this source code is governed by an MIT-style
;;; license that can be found in the LICENSE file or at
;;; https://opensource.org/licenses/MIT.

;;; A negative int32 or enum value is sign-extended to 64 bits on the wire: a
;;; ten-octet varint.  The expected octets below come from Python protobuf
;;; (SerializeToString on the same negative-int32.proto).  Readers keep the
;;; low 32 bits, so the legacy five-octet form still decodes.

(defpackage #:cl-protobufs.test.negative-int32
  (:use #:cl
        #:clunit)
  (:local-nicknames (#:pb #:cl-protobufs.negative-int32-test)
                    (#:pi #:cl-protobufs.implementation)
                    (#:proto #:cl-protobufs))
  (:export :run))

(in-package #:cl-protobufs.test.negative-int32)

(defsuite negative-int32-suite (cl-protobufs.test:root-suite))

(defun run (&key use-debugger)
  "Run all tests in the test suite.
Parameters
  USE-DEBUGGER: On assert failure bring up the debugger."
  (clunit:run-suite 'negative-int32-suite :use-debugger use-debugger
                                          :signal-condition-on-fail t))

;; SERIALIZE-TO-BYTES and DESERIALIZE-FROM-BYTES use these generated
;; functions; ENCODE-SLOW and DECODE-SLOW use the descriptor-driven ones.
(pi::make-serializer pb:neg-ints)
(pi::make-deserializer pb:neg-ints)

(defun hex (string)
  "The octets written in hex STRING."
  (let ((octets (make-array (/ (length string) 2)
                            :element-type '(unsigned-byte 8))))
    (dotimes (i (length octets) octets)
      (setf (aref octets i)
            (parse-integer string :start (* 2 i) :end (* 2 (1+ i)) :radix 16)))))

(defun encode-slow (msg)
  (let ((buffer (pi::make-octet-buffer 100)))
    (pi::serialize-message msg (proto:find-message-descriptor 'pb:neg-ints) buffer)
    (pi::concatenate-blocks (pi::compactify-blocks buffer))))

(defun decode-slow (octets)
  (pi::%deserialize (proto:find-message-descriptor 'pb:neg-ints)
                    octets 0 (length octets)))

(defun decode-fast (octets)
  (proto:deserialize-from-bytes 'pb:neg-ints octets))

(defmacro assert-encodes (expected-hex msg)
  "Assert that both serializers write MSG as EXPECTED-HEX and that both
deserializers read those octets back to an equal message."
  (let ((m (gensym "MSG"))
        (want (gensym "WANT")))
    `(let ((,m ,msg)
           (,want (hex ,expected-hex)))
       (assert-equalp ,want (proto:serialize-to-bytes ,m))
       (assert-equalp ,want (encode-slow ,m))
       (assert-true (proto:proto-equal ,m (decode-fast ,want)))
       (assert-true (proto:proto-equal ,m (decode-slow ,want))))))

(deftest singular-int32 (negative-int32-suite)
  (assert-encodes "08ffffffffffffffffff01" (pb:make-neg-ints :int-value -1))
  (assert-encodes "08f9ffffffffffffffff01" (pb:make-neg-ints :int-value -7))
  (assert-encodes "0880808080f8ffffffff01"
                  (pb:make-neg-ints :int-value (- (expt 2 31))))
  (assert-encodes "08ffffffff07"
                  (pb:make-neg-ints :int-value (1- (expt 2 31)))))

(deftest repeated-int32 (negative-int32-suite)
  (assert-encodes
   "10ffffffffffffffffff0110f9ffffffffffffffff011080808080f8ffffffff01"
   (pb:make-neg-ints :ints (list -1 -7 (- (expt 2 31))))))

(deftest packed-int32 (negative-int32-suite)
  (assert-encodes
   "1a1fffffffffffffffffff01f9ffffffffffffffff0180808080f8ffffffff0101"
   (pb:make-neg-ints :packed-ints (list -1 -7 (- (expt 2 31)) 1))))

(deftest negative-enum (negative-int32-suite)
  ;; Before 2.0.4 a negative enum value signalled a TYPE-ERROR on serialize
  ;; (upstream qitab/cl-protobufs#566).
  (assert-encodes "20feffffffffffffffff01" (pb:make-neg-ints :sign :neg))
  (assert-encodes "30feffffffffffffffff013001"
                  (pb:make-neg-ints :signs (list :neg :pos)))
  (assert-encodes "2a0bfeffffffffffffffff0101"
                  (pb:make-neg-ints :packed-signs (list :neg :pos)))
  (dolist (decode (list #'decode-fast #'decode-slow))
    (assert-eq :neg (pb:sign (funcall decode (hex "20feffffffffffffffff01"))))
    (assert-equal '(:neg :pos)
                  (pb:signs (funcall decode (hex "30feffffffffffffffff013001"))))))

(deftest legacy-five-octet-form (negative-int32-suite)
  ;; Older writers (cl-protobufs int32 before 2.0.4) wrote five octets.
  (dolist (decode (list #'decode-fast #'decode-slow))
    (assert-eql -7 (pb:int-value (funcall decode (hex "08f9ffffff0f"))))
    (assert-equal '(-7) (pb:ints (funcall decode (hex "10f9ffffff0f"))))
    (assert-equal '(-7) (pb:packed-ints (funcall decode (hex "1a05f9ffffff0f"))))
    (assert-eq :neg (pb:sign (funcall decode (hex "20feffffff0f"))))
    (assert-equal '(:neg) (pb:signs (funcall decode (hex "30feffffff0f"))))
    (assert-equal '(:neg :pos)
                  (pb:packed-signs (funcall decode (hex "2a06feffffff0f01"))))))

(deftest wire-level-int32 (negative-int32-suite)
  (assert-equalp '(-7 10) (multiple-value-list
                           (pi::decode-int32 (hex "f9ffffffffffffffff01") 0)))
  (assert-equalp '(-7 5) (multiple-value-list
                          (pi::decode-int32 (hex "f9ffffff0f") 0)))
  (assert-eql 10 (pi::packed-size '(-1) 'proto:int32))
  (assert-eql 1 (pi::packed-size '(1) 'proto:int32)))
