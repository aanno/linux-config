#!/bin/bash -x

export APP=navidrome
export DIST=fedora45
export IMAGE=localhost/${APP}:${DIST}

set -euo pipefail

GIT_ROOT=$(git rev-parse --show-toplevel)

CWD="$GIT_ROOT/build-with-docker"
MYCWD="$GIT_ROOT/build-rpms-on-podman"

rm -rf ./src/$APP/builddir/usr || true
# *.gz *.tgz
rm src/*.gz src/*.tgz || true
mkdir -p $MYCWD/src || true
podman rmi $IMAGE || true

mkdir -p $CWD/opt/owntone \
  $CWD/var/lib/apt $CWD/var/cache/apt \
  $CWD/var/lib/dnf $CWD/var/cache/dnf \
  $CWD/.cargo $CWD/.rustup;

podman build --pull -t $IMAGE \
  -v $CWD/var/lib/apt:/var/lib/apt:z \
  -v $CWD/var/cache/apt:/var/cache/apt:z \
  -v $CWD/var/lib/dnf:/var/lib/dnf:z \
  -v $CWD/var/cache/dnf:/var/cache/dnf:z \
  -v $CWD/opt:/opt:z \
  -v $CWD/.cargo:/root/.cargo:z \
  -v $CWD/.rustup:/root/.rustup:z \
  -v $MYCWD/src:/src:z \
  -v $GOPATH:/root/go:z \
  -f Containerfile.${APP}.${DIST};
