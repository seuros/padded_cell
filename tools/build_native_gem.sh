#!/bin/sh
# Run in order for both Ruby ABIs with a shared checkout:
#
#   docker run --rm -v "$PWD:/src" -w /src ruby:4.0-trixie tools/build_native_gem.sh x86_64-linux-gnu
#   docker run --rm -v "$PWD:/src" -w /src ruby:4.1-trixie tools/build_native_gem.sh x86_64-linux-gnu
#
# The extension needs glibc 2.34 (its newest symbol), not the build image's 2.41;
# alpine builds the musl gems.
set -eu
platform="$1"
upkg_installer="https://raw.githubusercontent.com/seuros/upkg/master/install.sh"

# Job containers get upkg from setup-upkg. Under plain docker run, install it:
# Debian images ship curl, Alpine only busybox wget. Download first: piped
# into sh, a failed download would run an empty script and succeed.
if ! command -v upkg >/dev/null 2>&1; then
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL -o /tmp/upkg-install.sh "$upkg_installer"
  else
    wget -qO /tmp/upkg-install.sh "$upkg_installer"
  fi
  sh /tmp/upkg-install.sh
fi

if [ -f /etc/alpine-release ]; then
  upkg install build-base clang-dev curl git
  # musl Rust links statically by default; a Ruby extension must be dynamic.
  export RUSTFLAGS="-C target-feature=-crt-static"
else
  upkg install clang libclang-dev curl git
fi

curl -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal --default-toolchain 1.99
. "$HOME/.cargo/env"

bundle install
if ruby -e 'exit RUBY_VERSION.start_with?("4.0.")'; then
  bundle exec rake compile
  mkdir -p pkg
  cp lib/padded_cell/padded_cell_native.so pkg/
else
  PADDED_CELL_DUAL_ABI=1 bundle exec rake clean "gem:native[$platform]"
fi
