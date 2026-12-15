;;; Copyright 2012-2020 Google LLC
;;;
;;; Use of this source code is governed by an MIT-style
;;; license that can be found in the LICENSE file or at
;;; https://opensource.org/licenses/MIT.

#.(unless (or #+asdf3.1 (version<= "3.1" (asdf-version)))
    (error "You need ASDF >= 3.1 to load this system correctly."))

(defsystem :cl-protobufs
  :name "CL Protobufs"
  :author "Scott McKay"
  :version "2.0.6"
  :licence "MIT-style"
  :maintainer ("Jon Godbout" "Carl Gay" "Ben Kuehnert")
  :description      "Protobufs for Common Lisp"
  :long-description
  "This is an implementation of Protocol Buffers for Common Lisp. It supports
both Protocol Buffer versions 2 and 3. We include the 'Well Known Types'
and functionality for working with them."
  :defsystem-depends-on (:cl-protobufs.asdf)
  :depends-on (:closer-mop
               ;; For SBCL we'll use its builtin UTF8 encoder/decoder.
               #-sbcl :babel
               :alexandria
               :trivial-garbage
               :cl-base64
               :local-time
               :float-features)
  ;; NOTE: minimal overlay spec for local package-op builds.  The CI publish
  ;; pipeline (.github/workflows/publish-oci.yml) builds the authoritative
  ;; overlays dynamically -- native/ additionally carries the shared libraries
  ;; bundled next to protoc-gen-cl-pb by scripts/bundle-protoc-plugin.sh.
  :properties (:cl-repo (:provides ("cl-protobufs" "cl-protobufs.asdf")
                          :overlays ((:platform (:os "darwin" :arch "arm64")
                                      :layers ((:role "native-library"
                                                :files (("lib/darwin-arm64/protoc" . "protoc")
                                                        ("lib/darwin-arm64/protoc-gen-cl-pb"
                                                         . "protoc-gen-cl-pb")))
                                               (:role "generated-source"
                                                :files (("generated/darwin-arm64/descriptor.lisp"
                                                         . "descriptor.lisp")
                                                        ("generated/darwin-arm64/any.lisp"
                                                         . "any.lisp")
                                                        ("generated/darwin-arm64/source_context.lisp"
                                                         . "source_context.lisp")
                                                        ("generated/darwin-arm64/type.lisp"
                                                         . "type.lisp")
                                                        ("generated/darwin-arm64/api.lisp"
                                                         . "api.lisp")
                                                        ("generated/darwin-arm64/duration.lisp"
                                                         . "duration.lisp")
                                                        ("generated/darwin-arm64/empty.lisp"
                                                         . "empty.lisp")
                                                        ("generated/darwin-arm64/field_mask.lisp"
                                                         . "field_mask.lisp")
                                                        ("generated/darwin-arm64/timestamp.lisp"
                                                         . "timestamp.lisp")
                                                        ("generated/darwin-arm64/wrappers.lisp"
                                                         . "wrappers.lisp")
                                                        ("generated/darwin-arm64/struct.lisp"
                                                         . "struct.lisp")))))
                                    (:platform (:os "linux" :arch "amd64")
                                      :layers ((:role "native-library"
                                                :files (("lib/linux-amd64/protoc" . "protoc")
                                                        ("lib/linux-amd64/protoc-gen-cl-pb"
                                                         . "protoc-gen-cl-pb")))
                                               (:role "generated-source"
                                                :files (("generated/linux-amd64/descriptor.lisp"
                                                         . "descriptor.lisp")
                                                        ("generated/linux-amd64/any.lisp"
                                                         . "any.lisp")
                                                        ("generated/linux-amd64/source_context.lisp"
                                                         . "source_context.lisp")
                                                        ("generated/linux-amd64/type.lisp"
                                                         . "type.lisp")
                                                        ("generated/linux-amd64/api.lisp"
                                                         . "api.lisp")
                                                        ("generated/linux-amd64/duration.lisp"
                                                         . "duration.lisp")
                                                        ("generated/linux-amd64/empty.lisp"
                                                         . "empty.lisp")
                                                        ("generated/linux-amd64/field_mask.lisp"
                                                         . "field_mask.lisp")
                                                        ("generated/linux-amd64/timestamp.lisp"
                                                         . "timestamp.lisp")
                                                        ("generated/linux-amd64/wrappers.lisp"
                                                         . "wrappers.lisp")
                                                        ("generated/linux-amd64/struct.lisp"
                                                         . "struct.lisp")))))
                                    (:platform (:os "linux" :arch "arm64")
                                      :layers ((:role "native-library"
                                                :files (("lib/linux-arm64/protoc" . "protoc")
                                                        ("lib/linux-arm64/protoc-gen-cl-pb"
                                                         . "protoc-gen-cl-pb")))
                                               (:role "generated-source"
                                                :files (("generated/linux-arm64/descriptor.lisp"
                                                         . "descriptor.lisp")
                                                        ("generated/linux-arm64/any.lisp"
                                                         . "any.lisp")
                                                        ("generated/linux-arm64/source_context.lisp"
                                                         . "source_context.lisp")
                                                        ("generated/linux-arm64/type.lisp"
                                                         . "type.lisp")
                                                        ("generated/linux-arm64/api.lisp"
                                                         . "api.lisp")
                                                        ("generated/linux-arm64/duration.lisp"
                                                         . "duration.lisp")
                                                        ("generated/linux-arm64/empty.lisp"
                                                         . "empty.lisp")
                                                        ("generated/linux-arm64/field_mask.lisp"
                                                         . "field_mask.lisp")
                                                        ("generated/linux-arm64/timestamp.lisp"
                                                         . "timestamp.lisp")
                                                        ("generated/linux-arm64/wrappers.lisp"
                                                         . "wrappers.lisp")
                                                        ("generated/linux-arm64/struct.lisp"
                                                         . "struct.lisp"))))))))
  :serial t
  :in-order-to ((test-op (test-op :cl-protobufs/tests)))
  :components
  ((:module "packages"
    :serial t
    :pathname ""
    :components
    ((:file "pkgdcl")))
   (:module "models"
    :serial t
    :pathname ""
    :depends-on ("packages")
    :components
    ((:file "utilities")
     (:file "model-classes")
     (:file "conditions")))
   (:module "parsing"
    :serial t
    :pathname ""
    :depends-on ("models")
    :components
    ((:file "parser")))
   (:module "schema"
    :serial t
    :pathname ""
    :depends-on ("models")
    :components
    (#+sbcl (:file "optimizer")
     (:file "define-proto")))
   (:module "serialization"
    :serial t
    :pathname ""
    :depends-on ("models")
    :components
    ((:file "buffers")
     (:file "text-format")
     (:file "wire-format")
     (:file "serialize")))
   (:module "misc"
    :serial t
    :pathname ""
    :depends-on ("models" "parsing" "schema" "serialization")
    :components
    ((:file "message-api")))
   ;; Vendored WKT Lisp (2.0-rc1 generated-source). Regular :file so load
   ;; does not require protoc — Windows / source-only installs work.
   ;; TODO(michaeldelago) Update well-known types to use their full path (ie google/protobuf/descriptor).
   (:module "well-known-types"
    :serial t
    :pathname ""
    :depends-on ("models" "misc")
    :components
    ((:module "generated"
      :pathname "wkt"
      :serial t
      :components
      ((:file "descriptor")
       (:file "any")
       (:file "source_context")
       (:file "type")
       (:file "api")
       (:file "duration")
       (:file "empty")
       (:file "field_mask")
       (:file "timestamp")
       (:file "wrappers")
       (:file "struct")))
     (:file "well-known-types")))
   (:module "json"
    :serial t
    :pathname ""
    :depends-on ("well-known-types" "serialization")
    :components ((:file "json")))))

(defsystem :cl-protobufs/tests
  :name "Protobufs Tests"
  :author "Scott McKay"
  :version "2.0.6"
  :licence "MIT-style"
  :maintainer ("Jon Godbout" "Carl Gay" "Ben Kuehnert")
  :description      "Test code for Protobufs for Common Lisp"
  :long-description "Test code for Protobufs for Common Lisp"
  :defsystem-depends-on (:cl-protobufs.asdf)
  :depends-on (:cl-protobufs :clunit2 :babel :trivial-benchmark)
  :serial t
  :pathname "tests/"
  :components
  ((:module "packages"
    :serial t
    :pathname ""
    :components ((:file "pkgdcl")))
   ;; TODO(cgay): do these tests really depend on each other in the ways that
   ;;   the :depends-on clauses imply? If so, why?
   ;;
   ;;   service-test.lisp is not included since the necessary fields in
   ;;   service-test.proto are not currently exported.

   (:module "root-suite"
    :serial t
    :pathname ""
    :components ((:file "root-suite")))

   (:module "wire-level-test"
    :serial t
    :pathname ""
    :depends-on ("packages")
    :components ((:file "varint-test")
                 (:file "wire-test")))

   (:module "descriptor-extensions"
    :serial t
    :pathname ""
    :components ((:protobuf-source-file "descriptor"
                  :proto-pathname "../google/protobuf/descriptor")
                 (:protobuf-source-file "proto2-descriptor-extensions"
                  :proto-pathname "../proto2-descriptor-extensions"
                  :depends-on ("descriptor")
                  :proto-search-path ("../google/protobuf/"))))

   ;; Google's own protocol buffers and protobuf definitions tests
   (:module "google-tests-proto"
    :serial t
    :pathname ""
    :components
            ((:protobuf-source-file "unittest_import")
             (:protobuf-source-file "unittest"
              :depends-on ("unittest_import"))))

   (:module "object-level-test"
    :serial t
    :pathname ""
    :depends-on ("wire-level-test")
    :components ((:protobuf-source-file "serialization")
                 (:file "serialization-test")
                 (:file "symbol-import-test")))

   (:module "brown-test"
    :serial t
    :pathname ""
    :depends-on ("object-level-test")
    :components ((:protobuf-source-file "testproto1")
                 (:protobuf-source-file "testproto2")
                 (:file "quick-test")))

   (:module "lisp-reference-test"
    :serial t
    :pathname ""
    :components ((:protobuf-source-file "package_test2")
                 (:protobuf-source-file "package_test1"
                  :depends-on ("package_test2"))
                 (:protobuf-source-file "forward_reference")
                 (:file "lisp-reference-test")))

   (:module "nested-extend-test"
    :serial t
    :pathname ""
    :components ((:protobuf-source-file "extend-base")
                 (:protobuf-source-file "extend"
                  :depends-on ("extend-base"))
                 (:protobuf-source-file "extend-other"
                  :depends-on ("extend-base"))
                 (:file "extend-test")))

   (:module "case-preservation-test"
    :serial t
    :pathname ""
    :components ((:protobuf-source-file "case-preservation")
                 (:file "case-preservation-test")))

   (:module "custom-methods-test"
    :serial t
    :pathname ""
    :components ((:protobuf-source-file "custom-proto")
                 (:file "custom-methods-test")))

   (:module "deserialize-test"
    :serial t
    :pathname ""
    :depends-on ("object-level-test")
    :components ((:file "deserialize-test")))

   (:module "enum-mapping-test"
    :serial t
    :pathname ""
    :components ((:protobuf-source-file "enum-mapping")
                 (:file "enum-mapping-test")))

   (:module "map-test"
    :serial t
    :pathname ""
    :components ((:protobuf-source-file "map-proto")
                 (:file "map-test")))

   (:module "oneof-test"
    :serial t
    :pathname ""
    :components ((:protobuf-source-file "oneof-proto")
                 (:file "oneof-test")))

   (:module "proto3-test"
    :serial t
    :pathname ""
    :components ((:protobuf-source-file "proto3")
                 (:file "proto3-test")))

   (:module "import-test"
    :serial t
    :pathname ""
    :components ((:protobuf-source-file "import-test-import-1")
                 (:protobuf-source-file "import-test-import-2")
                 (:protobuf-source-file "import-proto")
                 (:file "import-test")))

   (:module "import-public-test"
    :serial t
    :pathname ""
    :components ((:protobuf-source-file "import-public-sibling")
                 (:protobuf-source-file "import-public-target")
                 (:protobuf-source-file "import-public-middle")
                 (:protobuf-source-file "import-public-shim")
                 (:protobuf-source-file "import-public-consumer")
                 (:file "import-public-test")))

   (:module "lazy-test"
    :serial t
    :pathname ""
    :depends-on ("descriptor-extensions")
    :components ((:protobuf-source-file "lazy"
                  :proto-search-path ("../" "../google/protobuf/"))
                 (:file "lazy-test")))

   (:module "truncated-input-test"
    :serial t
    :pathname ""
    :depends-on ("root-suite")
    :components ((:protobuf-source-file "truncated-input")
                 (:file "truncated-input-test")))

   (:module "float-test"
    :serial t
    :pathname ""
    :components ((:protobuf-source-file "float")
                 (:file "float-test")))

   (:module "packed-test"
    :serial t
    :pathname ""
    :depends-on ("google-tests-proto")
    :components ((:protobuf-source-file "editions-2023")
                 (:file "packed-test")))

   (:module "serialize-to-bytes-test"
    :serial t
    :pathname ""
    :depends-on ("object-level-test")
    :components ((:file "serialize-to-bytes-test")))

   (:module "text-format-test"
    :serial t
    :pathname ""
    :depends-on ("descriptor-extensions")
    :components ((:protobuf-source-file "text-format"
                  :proto-search-path ("../" "../google/protobuf/"))
                 (:file "text-format-test")))

   (:module "json-test"
    :serial t
    :pathname ""
    :depends-on ("text-format-test")
    :components ((:protobuf-source-file "json_enumvalue_options"
                  :proto-pathname "../google/protobuf/json_enumvalue_options.proto"
                  :proto-search-path ("../" "../google/protobuf/"))
                 (:protobuf-source-file "json_options"
                  :proto-pathname "../google/protobuf/json_options.proto"
                  :proto-search-path ("../" "../google/protobuf/"))
                 (:protobuf-source-file "json-custom-enum"
                  :proto-search-path ("../" "../google/protobuf/"))
                 (:file "json-test")))

   (:module "zigzag-test"
    :serial t
    :pathname ""
    :components ((:protobuf-source-file "zigzag-proto")
                 (:file "zigzag-test")))

   (:module "well-known-types-test"
    :serial t
    :pathname ""
    :depends-on ("brown-test")
    :components ((:file "well-known-types-test")))

   (:module "google-test"
    :serial t
    :pathname ""
    :depends-on ("root-suite" "brown-test" "google-tests-proto")
    :components
            ((:file "full-test")
             (:static-file "golden_message.data")
             (:static-file "golden_packed_message.data")))

   ;; ABCL is slow, these tests take to long.
   #-abcl
   (:module "timing-test"
    :serial t
    :pathname ""
    :depends-on ("text-format-test")
    :components ((:protobuf-source-file "proto3")
                 (:protobuf-source-file "serialization")
                 (:file "timing-test")))
   (:module "vector-test"
    :serial t
    :pathname ""
    :depends-on ("descriptor-extensions")
    :components ((:protobuf-source-file "vector-proto"
                  :proto-search-path ("../" "../google/protobuf/"))
                 (:file "vector-test")))
   (:module "message-api-test"
    :serial t
    :pathname ""
    :depends-on ("root-suite" "google-tests-proto")
    :components ((:file "message-api-test")))
   (:module "deep-import"
    :serial t
    :pathname ""
    :components ((:protobuf-source-file "deep-import-test-1")
                 (:protobuf-source-file "deep-import/deep-import-test-2")
                 (:protobuf-source-file "deep-import-test-3"
                  :proto-pathname "deep-import/deep-import-test-3.proto")
                 (:protobuf-source-file "deep-import-proto"
                  :proto-search-path ("deep-import/"))
                 (:file "deep-import-test")))
   (:module "import-test-with-editions"
    :serial t
    :pathname ""
    :depends-on ("root-suite")
    :components ((:protobuf-source-file "import-proto-with-editions")
                 (:protobuf-source-file "editions-2023")
                 (:file "import-test-with-editions"))))
  :perform (test-op (o c)
                    (uiop:symbol-call '#:cl-protobufs.test '#:run-all)))
