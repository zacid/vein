#!/bin/sh
# Gets wgpu-native for Linux, and writes a Clang wrapper that links it into the program.
# Usage: tools/get-wgpu.sh DIR, then BLOOD_CC=DIR/wgpu-cc blood build -o vein
set -eu
version=v29.0.1.1
sum=95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a
mkdir -p "$1"
dir=$(cd "$1" && pwd)
curl -fsSL --retry 3 -o "$dir/wgpu.zip" \
    "https://github.com/gfx-rs/wgpu-native/releases/download/$version/wgpu-linux-x86_64-release.zip"
echo "$sum  $dir/wgpu.zip" | sha256sum -c -
unzip -qo "$dir/wgpu.zip" -d "$dir"
# With only the static library there, the linker cannot pick the shared one.
rm -f "$dir"/lib/*.so
cat > "$dir/wgpu-cc" <<EOF
#!/bin/sh
exec ${CC:-clang} -DUI_LINUX_HAS_WGPU=1 -I"$dir/include" -L"$dir/lib" "\$@"
EOF
chmod +x "$dir/wgpu-cc"
