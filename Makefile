SRCFILES = lib/*.ml lib/*.mli bin/*.ml bin/*.mli tests/*.ml

OCPINDENT = ocp-indent \
	--inplace \
	$(SRCFILES)

.PHONY: all
all :
	python3 update-version-string.py
	dune build @all

.PHONY: podman-build
podman-build:
	podman build --format docker -t localhost/opassage -f containers/Containerfile.opassage .

.PHONY: podman-build-with-refresh
podman-build-with-refresh:
	podman build --format docker --pull=newer --no-cache -t localhost/opassage -f containers/Containerfile.opassage .

.PHONY: podman-build-demo-vhs
podman-build-demo-vhs:
	podman build --format docker -t localhost/opassage-demo-vhs -f containers/Containerfile.demo-vhs .

.PHONY: podman-build-demo-vhs-with-refresh
podman-build-demo-vhs-with-refresh:
	podman build --format docker --pull=newer --no-cache -t localhost/opassage-demo-vhs -f containers/Containerfile.demo-vhs .

.PHONY: lock
lock:
	opam lock .

.PHONY: opam-file
opam-file:
	dune build @opam

.PHONY: release-build
release-build : opam-file
	python3 update-version-string.py
	dune build --release bin/opassage.exe
	mkdir -p release
	cp -f _build/default/bin/opassage.exe release/opassage
	chmod 755 release/opassage

.PHONY: release-static-build
release-static-build : opam-file
	python3 update-version-string.py
	OCAMLPARAM='_,ccopt=-static' dune build --release bin/opassage.exe
	mkdir -p release
	cp -f _build/default/bin/opassage.exe release/opassage
	chmod 755 release/opassage

.PHONY: release-static-build-arm
release-static-build-arm :
	python3 update-version-string.py
	OCAMLPARAM='_,ccopt=-static,fPIC' dune build --release bin/opassage.exe
	mkdir -p release
	cp -f _build/default/bin/opassage.exe release/opassage
	chmod 755 release/opassage

.PHONY: tests
tests :
	OCAMLRUNPARAM=b dune exec tests/main.exe --no-buffer --force

.PHONY: demo-vhs
demo-vhs :
	for file in demo-vhs-tapes/*; do ./demo-vhs.sh $$file; done
	rm dummy.gif

.PHONY: format
format :
	$(OCPINDENT)

.PHONY : clean
clean:
	dune clean
