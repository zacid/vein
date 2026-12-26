#!/bin/sh
# Starts dist/Vein.app, sends a request, and takes pictures. For CI.
set -eu
mkdir -p shots
export VEIN_HOME="$(mktemp -d)"
dist/Vein.app/Contents/MacOS/vein 2> shots/vein.log &
pid=$!
sleep 8
kill -0 $pid || { cat shots/vein.log; echo "Vein stopped"; exit 1; }
screencapture -x shots/mac-start.png || echo "No screen picture on this machine"
osascript -e 'tell application "System Events" to set frontmost of (first process whose unix id is '$pid') to true' \
    -e 'delay 1' -e 'tell application "System Events" to key code 36 using command down' || echo "Could not press keys on this machine"
sleep 6
screencapture -x shots/mac-sent.png || true
kill -0 $pid
ls -R "$VEIN_HOME"
kill $pid
