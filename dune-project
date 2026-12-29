(lang dune 3.24)

(name opassage)

(generate_opam_files true)

(source
 (github darrenldl/opassage))

(authors "Darren Li <darrenldldev@gmail.com>")

(maintainers "Darren Li <darrenldldev@gmail.com>")

(license MIT)

; (documentation https://url/to/documentation)

(package
 (name opassage)
 (synopsis "A short synopsis")
 (description "A longer description")
 (depends
   ocaml
   (containers (>= "3.12"))
   (fmt (>= "0.9.0"))
   (cmdliner (>= "2.0.0"))
   )
 (tags
  ("add topics" "to describe" your project)))

; See the complete stanza docs at https://dune.readthedocs.io/en/stable/reference/dune-project/index.html
