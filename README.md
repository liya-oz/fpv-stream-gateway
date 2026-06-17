# FPV Stream Gateway

The system converts an FPV camera source into a browser-compatible WebRTC stream.

## Overview

Pipeline: camera/file/RTSP → FFmpeg (publisher) → MediaMTX (RTSP server & WebRTC bridge) → Browser (WHEP/WebRTC or HLS)

## Run

Start all services in the background:

```bash
docker compose up -d
```

Bring everything down:

```bash
docker compose down
```

Tail MediaMTX logs:

```bash
docker compose logs -f mediamtx
```

Tail the FFmpeg publisher logs:

```bash
docker compose logs -f ffmpeg-stream
```

## Stream Endpoints

- RTSP (MediaMTX): `rtsp://localhost:8554/drone`
- WHEP / WebRTC (HTTP bridge): `http://localhost:8889/drone`
- The frontend served by the `frontend` service connects to WHEP at `http://localhost:8889/<stream>/whep`.

## Configuration

Edit `.env` in the project root to change the input file or destination URL:

```dotenv
FFMPEG_URL=rtsp://mediamtx:8554/drone
STREAM_PATH=drone
VIDEO_FILE=test.mp4
```

The FFmpeg publisher script at `services/stream/ffmpeg-stream.sh` sources `.env` when present.

## Connecting a real camera

Use UVC (USB webcam mode)
	 - Plug the camera into the host USB port and enable UVC on the camera.
	 - On Linux the device will appear as `/dev/videoN`.
	 - Verify device and formats:

```bash
sudo apt update && sudo apt install -y v4l-utils
v4l2-ctl --list-devices
ls -l /dev/video*
ffmpeg -f v4l2 -list_formats all -i /dev/video0
```

Example FFmpeg publish (UVC device):

```bash
ffmpeg -f v4l2 -framerate 60 -video_size 1280x720 -i /dev/video0 \
	-c:v libx264 -preset ultrafast -tune zerolatency -pix_fmt yuv420p -an \
	-f rtsp -rtsp_transport tcp rtsp://mediamtx:8554/drone
```

If the device already outputs H.264 (check `-input_format h264` support), prefer passthrough:

```bash
ffmpeg -f v4l2 -input_format h264 -framerate 60 -i /dev/video0 -c copy \
	-f rtsp -rtsp_transport tcp rtsp://mediamtx:8554/drone
```

Docker notes (accessing `/dev/video0` from the FFmpeg container)

In `docker-compose.yml` map the device into the service and optionally set `VIDEO_DEVICE`:

```yaml
services:
	stream:
		image: jrottenberg/ffmpeg:4.4-alpine
		devices:
			- "/dev/video0:/dev/video0"
		environment:
			- VIDEO_DEVICE=/dev/video0
		command: >
			-f v4l2 -framerate 60 -video_size 1280x720 -i /dev/video0
			-c:v libx264 -preset ultrafast -tune zerolatency -pix_fmt yuv420p -an
			-f rtsp -rtsp_transport tcp rtsp://mediamtx:8554/drone
```

- If device permissions block access, add the user to the `video` group or run the container with appropriate privileges. Avoid `privileged: true` unless necessary.

## Requirements

- Docker
- Docker Compose

## Quick status check

Verify MediaMTX receives the published RTSP stream:

```bash
docker logs mediamtx | grep RTSP
```

You should see a log line similar to:

```
is publishing to path 'drone'
```
<img width="1859" height="1147" alt="demo1" src="https://github.com/user-attachments/assets/6b80b864-aeaa-4f0d-bdd6-63c36ae81ddb" />

## Development

Open `frontend/index.html` in your browser (or access `http://localhost:3000` when Docker is running) to view the player.

## License

MIT
