#!/bin/sh
# Starts ./vein on a screen in memory, sends a request, and takes pictures. For CI.
set -eu
mkdir -p shots
export VEIN_HOME="$(mktemp -d)" LIBGL_ALWAYS_SOFTWARE=1
unset WAYLAND_DISPLAY || true
./vein 2> shots/vein.log &
pid=$!
sleep 8
kill -0 $pid || { cat shots/vein.log; echo "Vein stopped"; exit 1; }
import -window root shots/linux-start.png
win=$(xdotool search --name '^Vein$' | tail -1)
xdotool windowfocus "$win" || true
xdotool key ctrl+Return
sleep 6
import -window root shots/linux-sent.png
kill -0 $pid
colors=$(identify -format %k shots/linux-start.png)
echo "colors in the picture: $colors"
test "$colors" -gt 50 || { echo "The window is blank"; exit 1; }
ls -R "$VEIN_HOME"
kill $pid
