#!/usr/bin/env bash

podman run -it \
  -v ~/opassage:/home/opassage \
  --workdir /home/opassage \
  --env VISUAL=nano \
  --rm \
  localhost/opassage \
  /bin/bash --login
