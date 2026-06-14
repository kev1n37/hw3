#!/bin/bash

set -e

GENERATOR_IMAGE="hw-generator"
REPORTER_IMAGE="hw-reporter"
DATA_DIR="$(pwd)/data"
LOCAL_DATA_DIR="$(pwd)/local_data"

case "$1" in
  build_generator)
    docker build -t "$GENERATOR_IMAGE" ./generator
    ;;

  run_generator)
    mkdir -p "$DATA_DIR"
    docker run --rm -v "$DATA_DIR:/data" "$GENERATOR_IMAGE"
    ;;

  create_local_data)
    mkdir -p "$LOCAL_DATA_DIR"
    python3 ./generator/generate.py "$LOCAL_DATA_DIR"
    ;;

  build_reporter)
    docker build -t "$REPORTER_IMAGE" ./reporter
    ;;

  run_reporter)
    mkdir -p "$DATA_DIR"
    docker run --rm -v "$DATA_DIR:/data" "$REPORTER_IMAGE"
    ;;

  structure)
    find . -maxdepth 3 -print
    ;;

  clear_data)
    mkdir -p "$DATA_DIR"
    rm -f "$DATA_DIR"/*.csv "$DATA_DIR"/*.html
    ;;

  inside_generator)
    mkdir -p "$DATA_DIR"
    docker run --rm -v "$DATA_DIR:/data" "$GENERATOR_IMAGE" sh -c "ls -la /data"
    ;;

  inside_reporter)
    mkdir -p "$DATA_DIR"
    docker run --rm -v "$DATA_DIR:/data" "$REPORTER_IMAGE" sh -c "ls -la /data"
    ;;

  report_server)
    mkdir -p "$DATA_DIR"
    docker run --rm -p 8080:80 -v "$DATA_DIR:/usr/share/nginx/html:ro" nginx:alpine
    ;;

  *)
    echo "Использование: ./run.sh {build_generator|run_generator|create_local_data|build_reporter|run_reporter|structure|clear_data|inside_generator|inside_reporter|report_server}"
    exit 1
    ;;
esac
