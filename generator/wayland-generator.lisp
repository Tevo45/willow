;;;; a very blockheaded Wayland protocol binding generator

(defpackage :wayland-generator
  (:use :cl :alexandria :serapeum)
  (:shadow #:type)
  (:import-from :adopt)
  (:import-from :plump))

(in-package :wayland-generator)



(defclass argument ()
  ((name :type string :reader name :initarg :name)
   (type :type string :reader type :initarg :type)
   (interface :type (or string null) :reader interface :initarg :interface)))

(defun read-argument (node)
  (let ((name (plump:get-attribute node "name"))
        (type (plump:get-attribute node "type"))
        (interface (plump:get-attribute node "interface")))
    (make-instance 'argument
                   :name name
                   :type type
                   :interface interface)))

(defclass message ()
  ((parent :type interface :reader parent :initarg :parent)
   (id :type integer :reader id :initarg :id)
   (kind :type (member (:request :event)) :reader kind :initarg :kind)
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

(defun read-message (parent id node)
  (let ((kind (make-keyword (string-upcase (plump:tag-name node))))
        (name (plump:get-attribute node "name"))
        (description (car (plump:get-elements-by-tag-name node "description")))
        (arguments (plump:get-elements-by-tag-name node "arg")))
    (make-instance 'message
                   :parent parent
                   :id id
                   :kind kind
                   :name name
                   :description (when description (plump:text description))
                   :arguments (mapcar #'read-argument arguments))))

(defclass interface ()
  ((name :type string :reader name :initarg :name)
   (version :type string :reader version :initarg :version)
   (description :type (or string null) :reader description :initarg :description)
   (requests :type list :reader requests :initarg :requests)
   (events :type list :reader events :initarg :events)))

(defmethod print-object ((self interface) stream)
  (print-unreadable-object (self stream :type t :identity t)
    (format stream "~a, version ~a, ~d request~:p, ~d event~:p"
            (name self)
            (version self)
            (length (requests self))
            (length (events self)))))

(defun read-interface (node)
  (let* ((name (plump:get-attribute node "name"))
         (version (plump:get-attribute node "version"))
         (description (car (plump:get-elements-by-tag-name node "description")))
         (interface (make-instance 'interface
                                   :name name
                                   :version version
                                   :description (when description (plump:text description))))
         (messages (~>> (plump:children node)
                        (remove-if-not (lambda (node)
                                         (and (plump:element-p node)
                                              (let ((name (plump:tag-name node)))
                                                (or (string= name "request")
                                                    (string= name "event"))))))
                        (map 'list (partial #'read-message interface) (iota (length (plump:children node)))))))
    (reinitialize-instance interface
                           :requests (remove-if-not (partial #'eq :request) messages :key #'kind)
                           :events (remove-if-not (partial #'eq :event) messages :key #'kind))
    interface))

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
                   :name name
                   :copyright (when copyright (plump:text copyright))
                   :interfaces (mapcar #'read-interface interfaces))))



(defun adaify (string) (fmt "~:(~a~)" string))

(defun role-name (role) (adaify (symbol-name role)))

(defun type->ada (type)
  (etypecase-of wayland-type type
    ((eql :))))



(defvar *output* *standard-output*)
(defvar *role* :client)

(defmethod emit-specification ((message message))
  (format *output* "   procedure ~a (Object : in out ~a~{; ~{~a : ~a~}~});~%"
          (adaify (name message))
          (adaify (name (parent message)))
          (mapcar (lambda (arg)
                    (list (adaify (name arg)) (type->ada (type arg))))
                  (arguments message))))

(defmethod emit-specification ((interface interface))
  (let ((name (adaify (name interface))))
    (format *output* "   record ~a is abstract new Wayland_Object with null record;~%" name)
    (loop for request in (requests interface) do
      (emit-specification request))
    (loop for event in (events interface) do
      (emit-specification event))
    (format *output* "   overriding procedure Dispatch (Object : in out ~a; Length : Word; Opcode : Word);~%~%" name)))

(defmethod emit-specification ((protocol protocol))
  (format *output* "with Wayland.Protocol; use Wayland.Protocol;~%~%")
  (let ((package (fmt "Wayland.Protocol.~a.~a" (role-name *role*) (adaify (name protocol)))))
    (format *output* "package ~a is~%" package)
    (loop for interface in (interfaces protocol) do
      (emit-specification interface))
    (format *output* "end ~a;~%" package)))



(comment
  (defparameter *wayland.xml* #p"/gnu/store/zlgqphv489psnwm590ay7gcxv282qj21-wayland-1.24.0/share/wayland/wayland.xml")
  (defparameter *data* (plump:parse *wayland.xml*)))
