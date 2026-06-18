#!/bin/sh
set -e

SOURCE="${VIDEO_SOURCE:-/dev/video0}"

URL="${RTSP_BASE_URL}/${RTSP_STREAM_KEY}"

echo "CAMERA: $SOURCE"
echo "STREAM: $URL"

ffmpeg \
-f v4l2 \
-framerate "${FRAME_RATE:-30}" \
-video_size "${VIDEO_SIZE:-1280x720}" \
-i "$SOURCE" \
-c:v libx264 \
-preset ultrafast \
-tune zerolatency \
-pix_fmt yuv420p \
-an \
-f rtsp \
-rtsp_transport "${RTSP_TRANSPORT:-tcp}" \
"$URL"