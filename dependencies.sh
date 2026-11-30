#!/usr/bin/env bash
cd -- "$(dirname -- "$0")" && exec bash ../salt-local-bootstrap/salt-local-bootstrap.sh --install-dependencies "$PWD"
