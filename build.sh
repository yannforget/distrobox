#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

build() {
    podman build -t "localhost/$1:latest" "$1"
}

build arch

# Default to all derived images.
if (( $# == 0 )); then
    set -- dev
fi

for image in "$@"; do
    build "$image"
done
