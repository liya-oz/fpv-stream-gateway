    #!/bin/sh
    PROJECT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
VIDEO="$PROJECT_DIR/test.mp4"
ffmpeg \
-re \
-stream_loop -1 \
-i "$VIDEO" \
-c:v libx264 \
-preset ultrafast \
-tune zerolatency \
-pix_fmt yuv420p \
-an \
-f rtsp \
-rtsp_transport tcp \
rtsp://mediamtx:8554/drone