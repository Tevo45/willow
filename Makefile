####

LISP:=sbcl --disable-debugger
GPRBUILD:=gprbuild
GPRCLEAN:=gprclean

WAYLAND_XML:="$(shell pkg-config --variable=pkgdatadir wayland-scanner)/wayland.xml"

all: bin/main

bin/wayland-generator: generator/wayland-generator.asd generator/wayland-generator.lisp
	$(LISP) \
		--eval "(require 'asdf)" \
		--eval '(asdf:load-asd (truename "generator/wayland-generator.asd"))' \
		--eval '(asdf:make "wayland-generator")'

generated/wayland-protocol-server-wayland.ads: bin/wayland-generator
	bin/wayland-generator \
		-r client \
		-r server \
		-o generated \
		$(WAYLAND_XML)

bin/main: generated/wayland-protocol-server-wayland.ads
	$(GPRBUILD)

clean:
	$(GPRCLEAN)
	rm -rf generated
	rm -f bin/wayland-generator

.PHONY: clean all bin/main
