#!/bin/bash
unset XDG_RUNTIME_DIR
export DISPLAY=${DISPLAY:-:0}
xhost + >/dev/null 2>&1 || true
export GST_PLUGIN_PATH=/usr/lib/gstreamer-1.0
export INTEL_FORCE_PROBE='*'

CAPS_AR0820='video/x-raw,format=UYVY,width=3840,height=2160,framerate=30/1,pixel-aspect-ratio=1/1'
CAPS_ISX031='video/x-raw,format=UYVY,width=1920,height=1536,framerate=30/1,pixel-aspect-ratio=1/1'

PIDS=()
cleanup() {
    trap - INT TERM EXIT
    # SIGINT lets gst-launch send EOS and stop streaming properly before exit
    for p in "${PIDS[@]}"; do kill -INT "$p" 2>/dev/null; done
    wait
}
trap cleanup INT TERM EXIT

# video0/1: 2x AR0820 (DES0), video2/3: 2x ISX031 (DES0), video16-19: 4x ISX031 (DES1)
for n in 0 1 2 3 16 17 18 19; do
    [ -e /dev/video$n ] || { echo "skip: /dev/video$n not found" >&2; continue; }
    case $n in
        0|1) CAPS=$CAPS_AR0820 ;;
        *)   CAPS=$CAPS_ISX031 ;;
    esac
    gst-launch-1.0 v4l2src device=/dev/video$n ! "$CAPS" ! \
        fpsdisplaysink video-sink=glimagesink sync=false text-overlay=false -v &
    PIDS+=($!)
    # stagger stream-on; starting all streams concurrently races the CSI/serdes setup
    sleep 2
done

wait
