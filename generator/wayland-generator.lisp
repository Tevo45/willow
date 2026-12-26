;;;; a very blockheaded Wayland protocol binding generator

(defpackage :wayland-generator
  (:export #:main)
  (:use :cl :alexandria :serapeum)
  (:shadow #:type #:package-name)
  (:import-from :adopt)
  (:import-from :plump)
  (:import-from :trivial-indent)
  (:import-from :with-user-abort #:with-user-abort #:user-abort))

(in-package :wayland-generator)



(deftype wayland-type ()
  `(member :int :uint :fixed :object :new-id :string :array :fd))

(deftype wayland-role ()
  `(member :client :server))

(defclass argument ()
  ((name :type string :reader name :initarg :name)
   (type :type wayland-type :reader type :initarg :type)
   (interface :type (or string null) :reader interface :initarg :interface)
   (enum :type (or string null) :reader enum :initarg :enum)))

(defun normalize-name (name) (fmt "~:(~a~)" (string-downcase name)))

(defmethod depends-on ((self argument))
  (when-let (referencer (or (interface self) (enum self)))
    (when (string-contains-p "." referencer)
      (~>> referencer
           (split-sequence #\.)
           car
           normalize-name
           list))))

(defun read-argument (node)
  (let* ((name (plump:get-attribute node "name"))
         (enum (plump:get-attribute node "enum"))
         (type (~>> (plump:get-attribute node "type")
                    (substitute #\- #\_)
                    string-upcase
                    make-keyword))
         (interface (plump:get-attribute node "interface")))
    (make-instance 'argument
                   :name (normalize-name name)
                   :type type
                   :interface interface
                   :enum enum)))

(defclass message ()
  ((id :type integer :reader id :initarg :id)
   (kind :type (member :request :event) :reader kind :initarg :kind)
   (name :type string :reader name :initarg :name)
   (description :type (or string null) :reader description :initarg :description)
   (arguments :type list :reader arguments :initarg :arguments)))

(defmethod print-object ((self message) stream)
  (print-unreadable-object (self stream :type t :identity t)
    (format stream "(~a, id ~d) ~a (~{~{~a : ~a~}~^; ~})"
            (kind self)
            (id self)
            (name self)
            (mapcar (juxt #'name #'type) (arguments self)))))

(defmethod depends-on ((self message))
  (mapcan #'depends-on (arguments self)))

(defun read-message (id node)
  (let ((kind (make-keyword (string-upcase (plump:tag-name node))))
        (name (plump:get-attribute node "name"))
        (description (car (plump:get-elements-by-tag-name node "description")))
        (arguments (plump:get-elements-by-tag-name node "arg")))
    (make-instance 'message
                   :id id
                   :kind kind
                   :name (normalize-name name)
                   :description (when description (plump:text description))
                   :arguments (mapcar #'read-argument arguments))))

(defclass entry ()
  ((name :type string :reader name :initarg :name)
   (value :type integer :reader value :initarg :value)))

(defmethod print-object ((self entry) stream)
  (print-unreadable-object (self stream :type t :identity t)
    (format stream "~a = ~a" (name self) (value self))))

(defun parse-wayland-integer (string)
  (cond
    ((string-prefix-p "0x" string) (parse-integer (drop-prefix "0x" string) :radix 16))
    (t (parse-integer string))))

(defun read-entry (node)
  (let ((name (plump:get-attribute node "name"))
        (value (parse-wayland-integer (plump:get-attribute node "value"))))
    (make-instance 'entry
                   :name (normalize-name name)
                   :value value)))

(defclass enum ()
  ((name :type string :reader name :initarg :name)
   (entries :type list :reader entries :initarg :entries)))

(defmethod print-object ((self enum) stream)
  (print-unreadable-object (self stream :type t :identity t)
    (format stream "~a, ~a value~:p: (~{~a~^, ~})"
            (name self)
            (length (entries self))
            (mapcar #'name (entries self)))))

(defun read-enum (node)
  (let ((name (plump:get-attribute node "name"))
        (entries (plump:get-elements-by-tag-name node "entry")))
    ;; TODO: bitfields
    (make-instance 'enum
                   :name (normalize-name name)
                   :entries (mapcar #'read-entry entries))))

(defclass interface ()
  ((name :type string :reader name :initarg :name)
   (version :type string :reader version :initarg :version)
   (description :type (or string null) :reader description :initarg :description)
   (requests :type list :reader requests :initarg :requests)
   (events :type list :reader events :initarg :events)
   (enums :type list :reader enums :initarg :enums)
   (depends-on :type list :reader depends-on :initarg :depends-on)))

(defmethod print-object ((self interface) stream)
  (print-unreadable-object (self stream :type t :identity t)
    (format stream "~a, version ~a, ~d request~:p, ~d event~:p~@[, depends on ~{~a~^, ~}~]"
            (name self)
            (version self)
            (length (requests self))
            (length (events self))
            (depends-on self))))

(defun read-interface (node)
  (let* ((name (plump:get-attribute node "name"))
         (version (plump:get-attribute node "version"))
         (description (car (plump:get-elements-by-tag-name node "description")))
         (enums (mapcar #'read-enum (plump:get-elements-by-tag-name node "enum")))
         (messages (~>> (plump:children node)
                        (remove-if-not (lambda (node)
                                         (and (plump:element-p node)
                                              (let ((name (plump:tag-name node)))
                                                (or (string= name "request")
                                                    (string= name "event"))))))
                        (map 'list #'read-message (iota (length (plump:children node))))))
         (depends-on (~> (mapcan #'depends-on messages)
                         (remove-if #'null _)
                         (remove-duplicates :test #'string=))))
    (make-instance 'interface
                   :name (normalize-name name)
                   :version version
                   :description (when description (plump:text description))
                   :enums enums
                   :requests (remove-if-not (partial #'eq :request) messages :key #'kind)
                   :events (remove-if-not (partial #'eq :event) messages :key #'kind)
                   :depends-on depends-on)))

(defun sort-interfaces (interfaces)
  (let* ((by-name (set-hash-table interfaces :test #'equal :key #'name))
         (in-degrees (reduce (lambda (acc interface)
                               (loop for dependency in (depends-on interface) do
                                 (incf (gethash dependency acc 0)))
                               acc)
                             interfaces
                             :initial-value (make-hash-table :test #'equal)))
         (initial-queue (remove-if (op (> (gethash (name _) in-degrees 0) 0)) interfaces)))
    (nlet rec ((queue initial-queue)
               (result nil))
      (if (null queue)
          result
          (destructuring-bind (node &rest more-nodes) queue
            (rec (loop for dependency in (depends-on node)
                       if (zerop (decf (gethash dependency in-degrees)))
                         collect (gethash dependency by-name) into new-nodes
                       finally
                          (return (append more-nodes new-nodes)))
                 (cons node result)))))))

(defclass protocol ()
  ((name :type string :reader name :initarg :name)
   (copyright :type (or string null) :reader copyright :initarg :copyright)
   (interfaces :type list :reader interfaces :initarg :interfaces)))

(defmethod print-object ((self protocol) stream)
  (print-unreadable-object (self stream :type t :identity t)
    (format stream "~a with ~d interface~:p" (name self) (length (interfaces self)))))

(defun read-protocol (name root)
  (let* ((protocol (car (plump:get-elements-by-tag-name root "protocol")))
         (copyright (car (plump:get-elements-by-tag-name protocol "copyright")))
         (interfaces (plump:get-elements-by-tag-name protocol "interface")))
    (make-instance 'protocol
                   :name (normalize-name name)
                   :copyright (when copyright (plump:text copyright))
                   :interfaces (sort-interfaces (mapcar #'read-interface interfaces)))))



(defparameter *keywords*
  '("abort" "abs" "abstract" "accept" "access" "aliased" "all" "and" "array" "at"
    "begin" "body"
    "case" "constant" "declare" "delay" "delta" "digits" "do"
    "else" "elsif" "end" "entry" "exception" "exit"
    "for" "function"
    "generic" "goto"
    "if" "in" "interface" "is"
    "limited" "loop"
    "mod"
    "new" "not" "null"
    "of" "or" "others" "out" "overriding"
    "package" "parallel" "pragma" "private" "procedure" "protected"
    "raise" "range" "record" "rem" "renames" "requeue" "return" "reverse"
    "select" "separate" "some" "subtype" "synchronized"
    "tagged" "task" "terminate" "then" "type"
    "until" "use"
    "when" "while" "with"
    "xor"))

(defun adaify (string)
  (~>> (fmt "~:(~a~)~:[~;_Value~]" string (member (string-downcase string) *keywords* :test #'string=))
       (string-trim #(#\_))))

(defun role-name (role) (adaify (symbol-name role)))

(defun arg-type->ada (arg &optional consider-enum?)
  (let ((type (if (and consider-enum? (enum arg)) :enum (type arg))))
    (etypecase-of (or wayland-type (eql :enum)) type
      ((member :int :uint :fixed :string)
       (adaify (symbol-name (type arg))))
      ;; TODO: references to the proper object types
      ((member :object :new-id) "Object_Id")
      ((eql :array) "Byte_Array")
      ((eql :fd) "File_Descriptor")
      ((eql :enum) (enum-name (enum arg))))))

(defun qualified (arg type)
  (if (enum arg)
      type
      (fmt "Standard.Wayland.Protocol.~a" type)))

(defun abstractp (role kind)
  (or (and (eql role :client) (eql kind :event))
      (and (eql role :server) (eql kind :request))))

(defun abstract-interface-p (role interface)
  (not (emptyp (ecase role
                 (:client (events interface))
                 (:server (requests interface))))))

(defun package-name (role protocol-name)
  (fmt "Wayland.Protocol.~a.~a" (role-name role) (adaify protocol-name)))

(defun package-file-name (role protocol-name)
  (~>> (package-name role protocol-name)
       (substitute #\- #\.)
       string-downcase))

(defun specification-pathname (role protocol-name)
  (make-pathname :name (package-file-name role protocol-name)
                 :type "ads"
                 :version nil))

(defun body-pathname (role protocol-name)
  (make-pathname :name (package-file-name role protocol-name)
                 :type "adb"
                 :version nil))

(defun entry-name (enum entry)
  (adaify (fmt "~a_~a" (name enum) (name entry))))

(defun enum-name (name)
  (adaify (fmt "~a_Type" name)))



(defvar *output* *standard-output*)
(defvar *role* :client)

;; It would be neat if we could have the templates on external Ada files, rather than inside format strings

(defmethod emit-specification ((message message))
  (format *output* "      procedure ~a (Object : in out Proxy~{; ~{~a : ~a~}~})~:[~; is abstract~];~%"
          (adaify (name message))
          (mapcar (lambda (arg)
                    (list (adaify (name arg)) (qualified arg (arg-type->ada arg t))))
                  (arguments message))
          (abstractp *role* (kind message))))

(defmethod emit-specification ((enum enum))
  (format *output* "      type ~a is (~{~a~^, ~});~%"
          (enum-name (name enum))
          (mapcar (partial #'entry-name enum) (entries enum)))
  (format *output* "      for ~a use~%" (enum-name (name enum)))
  (format *output* "        (~{~{~a => ~a~}~^,~%         ~});~%~%"
          (~>> (entries enum)
               (sort _ #'< :key #'value)
               (mapcar (lambda (entry)
                         (list (entry-name enum entry) (value entry)))))))

(defmethod emit-specification ((interface interface))
  (let ((name (adaify (name interface))))
    (format *output* "   package ~a is~%" name)
    (format *output* "      type Proxy is~:[~; abstract~] new Standard.Wayland.Protocol.Wayland_Object with null record;~%~%"
            (abstract-interface-p *role* interface))
    (loop for enum in (enums interface) do
      (emit-specification enum))
    (when-let (requests (requests interface))
      (loop for request in requests do
        (emit-specification request))
      (format *output* "~%"))
    (when-let (events (events interface))
      (loop for event in events do
        (emit-specification event))
      (format *output* "~%"))
    (format *output* "      overriding procedure Dispatch (Object : in out Proxy; Length : Word; Opcode : Word);~%")
    (format *output* "   end ~a;~%~%" name)))

(defun length-expression (message)
  (~>> (arguments message)
       (mapcar (lambda (arg)
                 (etypecase-of wayland-type (type arg)
                   ((member :int :uint :fixed :object :new-id) 4)
                   ((eql :fd) 0)
                   ((member :string :array)
                    (fmt "4 + (((~a'Length + 3) / 4) * 4)" (adaify (name arg)))))))
       (cons 8)
       (fmt "~{~a~^ + ~}")))

(defmethod emit-body ((message message))
  (format *output* "      procedure ~a (Object : in out Proxy~{; ~{~a : ~a~}~}) is~%"
          (adaify (name message))
          (mapcar (lambda (arg)
                    (list (adaify (name arg)) (qualified arg (arg-type->ada arg t))))
                  (arguments message)))
  (format *output* "      begin~%")
  (format *output* "         Write_Object_Id (Stream_Access (Object.Stream), Object.Id);~%")
  (format *output* "         Word'Write (Stream_Access (Object.Stream), ~d);~%" (id message))
  (format *output* "         Word'Write (Stream_Access (Object.Stream), ~a);~%" (length-expression message))
  (loop for arg in (arguments message) do
    (format *output* "         Write_~a (~:[Stream_Access (Object.Stream)~;Object.Stream~], ~@[~a'Enum_Rep (~]~a~2:*~@[)~]);~%"
            (arg-type->ada arg)
            (eql :fd (type arg))
            (when (enum arg) (arg-type->ada arg t))
            (adaify (name arg))))
  (format *output* "      end ~a;~%~%" (adaify (name message))))

(defun emit-dispatcher (messages)
  (format *output* "      overriding procedure Dispatch (Object : in out Proxy; Length : Word; Opcode : Word) is~%")
  (format *output* "         Self   : Proxy'Class renames Proxy'Class (Object);~%")
  (format *output* "         Stream : Stream_Access renames Stream_Access (Object.Stream);~%")
  (format *output* "      begin~%")
  (format *output* "         case Opcode is~%")
  (loop for message in messages do
    (format *output* "            when ~a =>~%" (id message))
    (format *output* "               Self.~a~@[ (~{~{~@[~a'Val (~]Read_~a (~:[Stream~;Object.Stream~])~0@*~@[)~]~0^~}~^, ~})~];~%~%" ; gnarly!
            (adaify (name message))
            (mapcar (lambda (arg)
                      (list (when (enum arg) (arg-type->ada arg t))
                            (arg-type->ada arg)
                            (eq :fd (type arg))))
                    (arguments message))))
  (format *output* "            when others =>~%")
  (format *output* "              raise Unrecognized_Opcode;~%")
  (format *output* "         end case;~%")
  (format *output* "      end Dispatch;~%"))

(defmethod emit-body ((interface interface))
  (let ((name (adaify (name interface))))
    (multiple-value-bind (concrete abstract) (ecase *role*
                                               (:client (values (requests interface) (events interface)))
                                               (:server (values (events interface) (requests interface))))
      (format *output* "   package body ~a is~%" name)
      (loop for message in concrete do
        (emit-body message))
      (emit-dispatcher abstract)
      (format *output* "   end ~a;~%~%" name))))

(defun emit-header () (format *output* "with Wayland.Protocol;~%~%"))
(defun emit-package-prologue (name bodyp) (format *output* "package~:[~; body~] ~a is~%" bodyp name))
(defun emit-package-epilogue (name) (format *output* "end ~a;~%" name))

(defmethod emit-specification ((protocol protocol))
  (let ((package (package-name *role* (name protocol))))
    (emit-header)
    (emit-package-prologue package nil)
    (loop for interface in (interfaces protocol) do
      (emit-specification interface))
    (emit-package-epilogue package)))

(defmethod emit-body ((protocol protocol))
  (let ((package (package-name *role* (name protocol))))
    (emit-header)
    (emit-package-prologue package t)
    (loop for interface in (interfaces protocol) do
      (emit-body interface))
    (emit-package-epilogue package)))



(indent:define-indentation adopt:make-option (4 &body))

(defparameter *ui*
  (adopt:make-interface
   :name "wayland-generator"
   :summary "generate Ada bindings for Wayland protocols"
   :usage "[OPTIONS] xml"
   :help "An Ada binding generator for Wayland protocols, in the spirit of wayland-scanner and similar. This is currently developed as part of the Willow compositor, and outputs code that assumes it is being compiled within that codebase; it is, therefore, likely not to be very helpful for other projects seeking Wayland Ada bindings, at least as-is. Patches welcome!"
   :contents (list (adopt:make-option 'help
                     :long "help" :short #\h
                     :help "Display help and exit."
                     :reduce (constantly t))
                   (adopt:make-option 'name
                     :parameter "NAME"
                     :long "name" :short #\n
                     :initial-value nil
                     :help "The name of the protocol (defaults to the file name of the specification, minus extension)."
                     :reduce #'adopt:last)
                   (adopt:make-option 'output
                     :parameter "DIRECTORY"
                     :long "output" :short #\o
                     :initial-value (make-pathname :directory '(:relative) :name nil :type nil :version nil)
                     :reduce #'adopt:last
                     :help "The directory under which to output the bindings"
                     :key #'uiop:ensure-directory-pathname)
                   (adopt:make-option 'role
                     :parameter "ROLE"
                     :long "role" :short #\r
                     :initial-value nil
                     :help "The role for which to generate bindings (i.e. server or client, or both). This is a required option."
                     :reduce (flip #'cons)
                     :key (compose (op (the wayland-role _)) #'make-keyword #'string-upcase)))))

(defun run (xml-file name output roles)
  (let ((protocol (read-protocol name (plump:parse xml-file)))
        (*default-pathname-defaults* output))
    (ensure-directories-exist output)
    (loop for *role* in roles do
      (with-open-file (*output* (specification-pathname *role* name) :direction :output :if-exists :supersede)
        (emit-specification protocol))
      (with-open-file (*output* (body-pathname *role* name) :direction :output :if-exists :supersede)
        (emit-body protocol)))))

(defun main ()
  (handler-case
      (with-user-abort
        (multiple-value-bind (arguments options) (adopt:parse-options *ui*)
          (when (gethash 'help options)
            (adopt:print-help-and-exit *ui*))
          (unless (gethash 'role options)
            (format *error-output* "Please specify at least one role!~%~%")
            (adopt:print-help-and-exit *ui* :exit-code 1))
          (if (not (length= 1 arguments))
              (adopt:print-help-and-exit *ui* :exit-code 1)
              (destructuring-bind (xml-file) arguments
                (let ((xml-file (pathname xml-file)))
                  (run xml-file
                       (or (gethash 'name options) (pathname-name xml-file))
                       (gethash 'output options)
                       (gethash 'role options)))))))
    (error (e)
      (adopt:print-error-and-exit e))
    (user-abort ()
      (adopt:exit 1))))

(comment
  (defparameter *wayland.xml* #p"/gnu/store/zlgqphv489psnwm590ay7gcxv282qj21-wayland-1.24.0/share/wayland/wayland.xml")
  (defparameter *data* (plump:parse *wayland.xml*)))
