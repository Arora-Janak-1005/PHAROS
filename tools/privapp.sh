#!/usr/bin/env bash
# Installs PHAROS as a privileged system app through a systemless Magisk module, so AudioRecord may use
# VOICE_CALL / VOICE_UPLINK / VOICE_DOWNLINK / REMOTE_SUBMIX (needs CAPTURE_AUDIO_OUTPUT, which Android
# only grants to privileged apps). Nothing on /system is modified: Magisk overlays the files at boot.
#
#   tools/privapp.sh install [--reboot]   push the release APK + allowlist into a Magisk module
#   tools/privapp.sh grant                runtime permissions + battery exemption (after the reboot)
#   tools/privapp.sh status               is it privileged now?
#   tools/privapp.sh remove [--reboot]    delete the module (Magisk removes it on the next boot)
#
# Build first:  flutter build apk --release --target-platform android-arm64
# The phone shows a Magisk "Superuser request" for the shell on first use: tap Grant.
# Recovery if a boot ever hangs: boot to safe mode (hold Vol-Down while booting) - Magisk disables modules there.
set -euo pipefail
export MSYS_NO_PATHCONV=1 # Git Bash would otherwise rewrite /data/... into a Windows path

PKG=com.example.pharos
MOD=/data/adb/modules/pharos_privapp
APK="${APK:-build/app/outputs/flutter-apk/app-release.apk}"

su_sh() { adb shell "su -c \"$1\""; }

need_phone() {
  [[ "$(adb get-state 2>/dev/null)" == "device" ]] || { echo "No authorised adb device. Enable USB debugging and accept the prompt."; exit 1; }
  su_sh id | grep -q 'uid=0' || { echo "su did not return root. Approve the Magisk prompt on the phone and retry."; exit 1; }
}

case "${1:-}" in
  install)
    need_phone
    [[ -f "$APK" ]] || { echo "Missing $APK. Run: flutter build apk --release --target-platform android-arm64"; exit 1; }
    tmp="$(dirname "$APK")/pharos_setup.sh" # relative path: adb.exe cannot see Git Bash /tmp
    cat > "$tmp" <<EOF
set -e
M=$MOD
mkdir -p \$M/system/priv-app/Pharos \$M/system/etc/permissions
cp /data/local/tmp/Pharos.apk \$M/system/priv-app/Pharos/Pharos.apk
cat > \$M/system/etc/permissions/privapp-permissions-pharos.xml <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<permissions>
    <privapp-permissions package="$PKG">
        <permission name="android.permission.CAPTURE_AUDIO_OUTPUT"/>
    </privapp-permissions>
</permissions>
XML
cat > \$M/module.prop <<'PROP'
id=pharos_privapp
name=PHAROS privileged app
version=1
versionCode=1
author=PHAROS team
description=Installs PHAROS under /system/priv-app so it can capture call audio.
PROP
chown -R root:root \$M
find \$M -type d -exec chmod 755 {} +
find \$M -type f -exec chmod 644 {} +
chcon -R u:object_r:system_file:s0 \$M/system
rm -f /data/local/tmp/Pharos.apk
echo module installed at \$M
EOF
    adb push "$APK" /data/local/tmp/Pharos.apk
    adb push "$tmp" /data/local/tmp/pharos_setup.sh
    su_sh "sh /data/local/tmp/pharos_setup.sh; rm -f /data/local/tmp/pharos_setup.sh"
    rm -f "$tmp"
    # A normal install of the same package would fight the system copy; start clean.
    adb shell pm uninstall "$PKG" >/dev/null 2>&1 || true
    echo "Done. Reboot the phone to activate it, then run: tools/privapp.sh grant"
    if [[ "${2:-}" == "--reboot" ]]; then adb reboot; fi
    ;;
  grant)
    need_phone
    adb shell pm grant "$PKG" android.permission.RECORD_AUDIO
    adb shell pm grant "$PKG" android.permission.POST_NOTIFICATIONS
    adb shell pm grant "$PKG" android.permission.READ_PHONE_STATE      # the sign-in screen reads the SIM numbers
    adb shell pm grant "$PKG" android.permission.READ_PHONE_NUMBERS
    su_sh "dumpsys deviceidle whitelist +$PKG"          # exempt from Doze / battery optimisation
    su_sh "cmd appops set $PKG RUN_ANY_IN_BACKGROUND allow"
    echo "Granted. Open the app once so the service starts."
    ;;
  status)
    adb shell pm path "$PKG" || { echo "not installed"; exit 1; }
    adb shell dumpsys package "$PKG" | grep -E "CAPTURE_AUDIO_OUTPUT|RECORD_AUDIO|PRIVILEGED|codePath" | head
    ;;
  remove)
    need_phone
    su_sh "touch $MOD/remove"
    echo "Marked for removal; takes effect on the next boot."
    if [[ "${2:-}" == "--reboot" ]]; then adb reboot; fi
    ;;
  *)
    sed -n '2,13p' "$0"
    ;;
esac
