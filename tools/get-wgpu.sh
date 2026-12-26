#!/bin/sh
# Installs wgpu-native, which draws the window on Linux, into /usr/local. Run it with sudo.
# Only the static library goes there, so that it becomes a part of the program.
set -eu
version=v29.0.1.1
sum=95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
curl -fsSL --retry 3 -o "$dir/wgpu.zip" \
    "https://github.com/gfx-rs/wgpu-native/releases/download/$version/wgpu-linux-x86_64-release.zip"
echo "$sum  $dir/wgpu.zip" | sha256sum -c -
unzip -qo "$dir/wgpu.zip" -d "$dir"
mkdir -p /usr/local/include /usr/local/lib
cp -R "$dir/include/webgpu" /usr/local/include/
install -m 644 "$dir/lib/libwgpu_native.a" /usr/local/lib/libwgpu_native.a
