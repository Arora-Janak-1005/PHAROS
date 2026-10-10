#!/system/bin/sh
# Runs ON THE PHONE as root (so a USB drop can't spoil the test). Dials, waits for the call to be
# answered, starts the all-sources probe at that moment (PharosService hook), then lets the normal
# call pipeline capture, and hangs up. Started by tools/call_test_run.sh <number> [probe]. Default mode only
# lets the normal pipeline record; "probe" first measures every call source at once.
NUM="$1"
PKG=com.example.pharos
log() { echo "$(date +%T) $*"; }

log "dialing"
am start -a android.intent.action.CALL -d "tel:$NUM" > /dev/null

n=0
while [ $n -lt 120 ]; do # up to 60 s for the other side to answer
  dumpsys telecom | grep -q "state=ACTIVE" && break # not the bare word: "ActiveEarpieceRoute" appears while dialing
  sleep 0.5
  n=$((n + 1))
done
if [ $n -ge 120 ]; then
  log "never answered, hanging up"
  input keyevent KEYCODE_ENDCALL
  exit 1
fi

log "answered; audio: $(dumpsys audio | grep -m1 -i 'mode:')"
input keyevent KEYCODE_SLEEP # screen off: a stray touch can't press End on the in-call screen (it did once)
if [ "$2" = "probe" ]; then
  am start-foreground-service -n $PKG/.PharosService -a pharos.PROBE --ei seconds 24 > /dev/null
  log "probe started (24 s, all call sources at once)"
  sleep 42 # probe 24 s, then ~18 s of normal pipeline capture
else
  log "pipeline capture running (remote + local tracks)"
  sleep 52 # the normal pipeline records the whole call by itself
fi
log "hanging up"
input keyevent KEYCODE_ENDCALL
log "done"
