# FPV Stream Gateway

The system converts an FPV camera source into a browser-compatible WebRTC stream.

## Overview

Pipeline: /dev/video0 ( FHD ) → FFmpeg (publisher) → MediaMTX (RTSP server & WebRTC bridge) → Browser (WHEP/WebRTC or HLS)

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

## Development

Open `frontend/index.html` in your browser (or access `http://localhost:3000` when Docker is running) to view the player.

## License

MIT


1) ffplay -rtsp_transport tcp rtsp://192.168.42.129:8554/fpv_stream 

/fpv-stream-gateway$ ffplay -rtsp_transport tcp rtsp://192.168.42.129:8554/fpv_stream
ffplay version 4.4.2-0ubuntu0.22.04.1+esm11 Copyright (c) 2003-2021 the FFmpeg developers
  built with gcc 11 (Ubuntu 11.4.0-1ubuntu1~22.04.2)
  configuration: --prefix=/usr --extra-version=0ubuntu0.22.04.1+esm11 --toolchain=hardened --libdir=/usr/lib/x86_64-linux-gnu --incdir=/usr/include/x86_64-linux-gnu --arch=amd64 --enable-gpl --disable-stripping --enable-gnutls --enable-ladspa --enable-libaom --enable-libass --enable-libbluray --enable-libbs2b --enable-libcaca --enable-libcdio --enable-libcodec2 --enable-libdav1d --enable-libflite --enable-libfontconfig --enable-libfreetype --enable-libfribidi --enable-libgme --enable-libgsm --enable-libjack --enable-libmp3lame --enable-libmysofa --enable-libopenjpeg --enable-libopenmpt --enable-libopus --enable-libpulse --enable-librabbitmq --enable-librubberband --enable-libshine --enable-libsnappy --enable-libsoxr --enable-libspeex --enable-libsrt --enable-libssh --enable-libtheora --enable-libtwolame --enable-libvidstab --enable-libvorbis --enable-libvpx --enable-libwebp --enable-libx265 --enable-libxml2 --enable-libxvid --enable-libzimg --enable-libzmq --enable-libzvbi --enable-lv2 --enable-omx --enable-openal --enable-opencl --enable-opengl --enable-sdl2 --enable-pocketsphinx --enable-librsvg --enable-libmfx --enable-libdc1394 --enable-libdrm --enable-libiec61883 --enable-chromaprint --enable-frei0r --enable-libx264 --enable-shared
  libavutil      56. 70.100 / 56. 70.100
  libavcodec     58.134.100 / 58.134.100
  libavformat    58. 76.100 / 58. 76.100
  libavdevice    58. 13.100 / 58. 13.100
  libavfilter     7.110.100 /  7.110.100
  libswscale      5.  9.100 /  5.  9.100
  libswresample   3.  9.100 /  3.  9.100
  libpostproc    55.  9.100 / 55.  9.100
Input #0, rtsp, from 'rtsp://192.168.42.129:8554/fpv_stream':=0/0   
  Metadata:
    title           : LIVE555 Streaming Media v2018.02.28
    comment         : LIVE555 Streaming Media v2018.02.28
  Duration: N/A, start: 0.433300, bitrate: N/A
  Stream #0:0: Video: h264 (High), yuv420p(progressive), 1280x720, 30 fps, 30 tbr, 90k tbn, 60 tbc
Switch subtitle stream from #-1 to #-1 vq=   37KB sq=    0B f=0/0   
   5.23 M-V:  0.029 fd=   0 aq=    0KB vq=   47KB sq=    0B f=0/0   
dionemmpap@dionemmpap-ThinkPad-T16-Gen-3:~/fpv-stream-gateway$ 

