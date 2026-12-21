;;;;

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
  ((id :type integer :reader id :initarg :id)
   (kind :type (member (:request :event)) :reader kind :initarg :kind)
   (name :type string :reader name :initarg :name)
   (description :type (or string null) :reader description :initarg :description)
   (arguments :type list :reader arguments :initarg :arguments)))

(defun read-message (id node)
  (let ((kind (make-keyword (string-upcase (plump:tag-name node))))
        (name (plump:get-attribute node "name"))
        (description (car (plump:get-elements-by-tag-name node "description")))
        (arguments (plump:get-elements-by-tag-name node "arg")))
    (make-instance 'message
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

(defun read-interface (node)
  (let ((name (plump:get-attribute node "name"))
        (version (plump:get-attribute node "version"))
        (description (car (plump:get-elements-by-tag-name node "description")))
        (messages (~>> (plump:children node)
                       (remove-if-not (lambda (node)
                                        (and (plump:element-p node)
                                             (let ((name (plump:tag-name node)))
                                               (or (string= name "request")
                                                   (string= name "event"))))))
                       (map 'list #'read-message (iota (length (plump:children node)))))))
    (make-instance 'interface
                   :name name
                   :version version
                   :description (when description (plump:text description))
                   :requests (remove-if-not (partial #'eq :request) messages :key #'kind)
                   :events (remove-if-not (partial #'eq :event) messages :key #'kind))))

(defclass protocol ()
  ((copyright :type (or string null) :reader copyright :initarg :copyright)
   (interfaces :type hash-table :reader interfaces :initarg :interfaces)))

(defun read-protocol (root)
  (let* ((protocol (car (plump:get-elements-by-tag-name root "protocol")))
         (copyright (car (plump:get-elements-by-tag-name protocol "copyright")))
         (interfaces (plump:get-elements-by-tag-name protocol "interface")))
    (make-instance 'protocol
                   :copyright (when copyright (plump:text copyright))
                   :interfaces (~> (mapcar #'read-interface interfaces)
                                   (set-hash-table :key #'name)))))



(comment
  (defparameter *wayland.xml* #p"/gnu/store/zlgqphv489psnwm590ay7gcxv282qj21-wayland-1.24.0/share/wayland/wayland.xml")
  (defparameter *data* (plump:parse *wayland.xml*)))
