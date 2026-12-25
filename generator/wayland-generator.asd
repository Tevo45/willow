;;;;

(defsystem "wayland-generator"
  :depends-on ("wayland-generator/wayland-generator")
  :class :package-inferred-system
  :entry-point "wayland-generator:main"
  :build-pathname #.(make-pathname :directory '(:relative :up "bin") :name "wayland-generator")
  :build-operation program-op)
