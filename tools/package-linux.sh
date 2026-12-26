#!/bin/sh
# Makes dist/vein-linux-x86_64.tar.gz from ./vein.
set -eu
cd "$(dirname "$0")/.."
out=dist/vein-linux-x86_64
rm -rf "$out"
mkdir -p "$out"
cp vein LICENSE tools/vein.png tools/vein.desktop tools/install-linux.sh "$out/"
tar -C dist -czf "$out.tar.gz" vein-linux-x86_64
