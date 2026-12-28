#!/bin/sh
# Avoid the unauthenticated GitHub releases API on shared CI runners.
set -eu
archive=$(mktemp)
trap 'rm -f "$archive"' EXIT
fetch -qo "$archive" https://github.com/seuros/upkg/releases/download/upkg-v0.21.2/upkg-v0.21.2-x86_64-unknown-freebsd.tar.gz
sha256 -q -c 5d1a1e33ca3af7cce49c70b9760e78ea8cbeb5160ebc8caf573e80264f3d0a09 "$archive"
mkdir -p /usr/local/bin
tar -xzf "$archive" -C /usr/local/bin upkg
