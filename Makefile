####

LISP:=sbcl --disable-debugger

bin/wayland-generator: generator/wayland-generator.asd generator/wayland-generator.lisp
	$(LISP) \
		--eval "(require 'asdf)" \
		--eval '(asdf:load-asd (truename "generator/wayland-generator.asd"))' \
		--eval '(asdf:make "wayland-generator")'
