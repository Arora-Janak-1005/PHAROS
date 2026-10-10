#!/usr/bin/env bash
# Places a real call from the phone and measures every audio source (see call_test.sh for the phone side).
#   tools/call_test_run.sh <number>
# Script for the two people on the call, in turns, phone at the ear:
#   remote person counts 1-10, you count 1-10, 8 s silence, then repeat. It hangs up after ~50 s.
# Turn on "Keep chunks on disk (debug)" in Preferences first if you also want the pipeline's chunks.
# Results: tools/call_test_run.sh prints the commands to read them.
set -euo pipefail
export MSYS_NO_PATHCONV=1 # Git Bash would otherwise rewrite /data/... into a Windows path

NUM="${1:?usage: tools/call_test_run.sh <number> [probe]}"
MODE="${2:-pipeline}"
PKG=com.example.pharos

adb push "$(dirname "$0")/call_test.sh" /data/local/tmp/call_test.sh > /dev/null
adb shell "su -c 'rm -rf /sdcard/Android/data/$PKG/files/probe /data/local/tmp/call_test.log; nohup sh /data/local/tmp/call_test.sh $NUM $MODE > /data/local/tmp/call_test.log 2>&1 < /dev/null &'"
echo "Dialing. The phone runs the test by itself (a USB drop will not spoil it). When it hangs up:"
echo "  adb shell su -c 'cat /data/local/tmp/call_test.log'"
echo "  adb logcat -d -s PHAROS:I | grep PROBE        # per-source loudness timelines (dBFS per 500 ms)"
echo "  adb pull /sdcard/Android/data/$PKG/files/probe  # one WAV per source"
