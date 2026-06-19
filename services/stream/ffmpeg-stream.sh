#!/bin/sh
set -e

SOURCE="${RTSP_INPUT}"
URL="${RTSP_OUTPUT}"

echo "================================="
echo "FPV STREAM STARTING"
echo "INPUT : $SOURCE"
echo "OUTPUT: $URL"
echo "================================="

ffmpeg -hide_banner -loglevel info \
-rtsp_transport tcp \
-fflags nobuffer \
-flags low_delay \
-probesize 32 \
-analyzeduration 0 \
-i "$SOURCE" \
-c copy \
-f rtsp \
"$URL"