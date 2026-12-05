#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"
docker build -t bmetimg .
docker run --rm --name bmetaap -p 127.0.0.1:8080:8080 -p 127.0.0.1:5000:5000 -v "$PWD/app/controllers/db:/bmeta/app/controllers/db" bmetimg
