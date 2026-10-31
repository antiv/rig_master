#!/usr/bin/env bash
set -e

SIM_ID="BE1550D5-1632-43D7-8282-5335096F5681"
TRIGGER_FLAG="/tmp/rigmaster_recording_trigger.flag"
DONE_FLAG="/tmp/rigmaster_recording_done.flag"
PID_FILE="/tmp/rigmaster_record.pid"
RAW_VIDEO="/tmp/raw_rigmaster_capture.mp4"
FINAL_VIDEO="marketing/review_video/RigMaster_AppReview_Demo.mp4"

# Clean previous flags and processes
pkill -9 -f "recordVideo" 2>/dev/null || true
sleep 1
rm -f "$TRIGGER_FLAG" "$DONE_FLAG" "$PID_FILE" "$RAW_VIDEO"

# Set pristine status bar for App Store demo
xcrun simctl status_bar "$SIM_ID" override \
  --time "9:41" \
  --dataNetwork "wifi" \
  --wifiMode "active" \
  --wifiBars 3 \
  --cellularMode "active" \
  --cellularBars 4 \
  --batteryState "charged" \
  --batteryLevel 100

echo "Starting background recording watcher..."
(
  while [ ! -f "$TRIGGER_FLAG" ]; do
    sleep 0.05
  done
  echo "Trigger detected! Starting simctl recordVideo immediately..."
  xcrun simctl io "$SIM_ID" recordVideo --codec=h264 --force "$RAW_VIDEO" &
  REC_PID=$!
  echo "$REC_PID" > "$PID_FILE"
  echo "Recording started with PID $REC_PID"
) &
WATCHER_PID=$!

echo "Launching Flutter Integration Test on Simulator..."
fvm flutter test integration_test/review_demo_recording_test.dart -d "$SIM_ID"

echo "Test finished. Stopping recording..."
if [ -f "$PID_FILE" ]; then
  REC_PID=$(cat "$PID_FILE")
  echo "Sending SIGINT to recordVideo PID $REC_PID..."
  kill -2 "$REC_PID" 2>/dev/null || true
  # Wait for simctl to finalize video header
  sleep 3
fi

kill -9 "$WATCHER_PID" 2>/dev/null || true

if [ ! -f "$RAW_VIDEO" ]; then
  echo "Error: Raw video was not recorded!"
  exit 1
fi

echo "Raw video recorded successfully. Finalizing with ffmpeg..."
# Convert and optimize for QuickTime / Safari / Apple App Store Review
ffmpeg -i "$RAW_VIDEO" \
  -c:v libx264 \
  -pix_fmt yuv420p \
  -preset fast \
  -crf 20 \
  -r 30 \
  -movflags +faststart \
  -y "$FINAL_VIDEO"

echo "Clean video created at $FINAL_VIDEO"
