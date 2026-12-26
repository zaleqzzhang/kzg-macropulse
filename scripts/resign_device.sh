#!/usr/bin/env bash
# Re-signs and reinstalls the local Debug build of MacroPulse onto a paired iPhone
# using the free Personal Team, resetting the 7-day provisioning-profile expiry.
#
# Usage:
#   scripts/resign_device.sh [device-udid]
#
#   - device-udid : optional. Defaults to $MACROPULSE_DEVICE_ID, otherwise the first
#                   paired, Developer-Mode-enabled iPhone/iPad reported by devicectl.
#   - Renews only when the currently built profile has < 36 h left (or is missing).
#     Set FORCE=1 to always rebuild + reinstall.
#
# Requirements: Xcode (xcodebuild), xcodegen, a paired iPhone reachable over USB or
# the same Wi-Fi network, and Developer Mode enabled on the device.
# Logs: ~/Library/Logs/macropulse-resign.log
#
# Local signing (Personal Team + personal bundle IDs) lives in project.local.yml,
# which is gitignored; without it the script falls back to project.yml.

set -euo pipefail

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:${PATH:-}"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

LOG_FILE="$HOME/Library/Logs/macropulse-resign.log"
mkdir -p "$(dirname "$LOG_FILE")"
log() { printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" | tee -a "$LOG_FILE"; }

SPEC="project.local.yml"
[ -f "$SPEC" ] || SPEC="project.yml"
DERIVED_DATA="build/DerivedDataLocal"
APP_PATH="$DERIVED_DATA/Build/Products/Debug-iphoneos/MacroPulse.app"
PROFILE_PATH="$APP_PATH/embedded.mobileprovision"
RENEW_THRESHOLD_SECONDS=129600   # 36 hours

# Bundle ID of the app target (first PRODUCT_BUNDLE_IDENTIFIER in the spec).
BUNDLE_ID="$(grep -m1 -E 'PRODUCT_BUNDLE_IDENTIFIER:' "$SPEC" | awk '{print $2}' | tr -d '"')"
if [ -z "$BUNDLE_ID" ]; then
  log "ERROR: cannot read PRODUCT_BUNDLE_IDENTIFIER from $SPEC"
  exit 1
fi

resolve_device() {
  local udid="${1:-${MACROPULSE_DEVICE_ID:-}}"
  if [ -n "$udid" ]; then printf '%s\n' "$udid"; return 0; fi
  local json
  json="$(mktemp /tmp/macropulse-devices.XXXXXX.json)"
  xcrun devicectl list devices --json-output "$json" >/dev/null 2>&1 || true
  python3 - "$json" <<'PY' 2>/dev/null || true
import json, re, sys
try:
    data = json.load(open(sys.argv[1]))
except Exception:
    sys.exit(0)
for dev in data.get('result', {}).get('devices', []):
    props = dev.get('deviceProperties', {})
    if props.get('developerModeStatus') not in (None, 'enabled'):
        continue
    if props.get('platform') not in (None, 'iOS'):
        continue
    conn = dev.get('connectionProperties', {})
    if conn.get('pairingState') != 'paired':
        continue
    for host in conn.get('localHostnames', []) or []:
        m = re.match(r'^([0-9A-Fa-f]{8}-[0-9A-Fa-f]{16})\.coredevice\.local$', host)
        if m:
            print(m.group(1)); sys.exit(0)
    ident = dev.get('identifier')
    if ident:
        print(ident); sys.exit(0)
PY
  rm -f "$json"
}

profile_remaining_seconds() {
  [ -f "$PROFILE_PATH" ] || { echo 0; return 0; }
  security cms -D -i "$PROFILE_PATH" 2>/dev/null > /tmp/macropulse-profile.plist || { echo 0; return 0; }
  python3 - <<'PY' 2>/dev/null || echo 0
import plistlib, datetime
try:
    d = plistlib.load(open('/tmp/macropulse-profile.plist', 'rb'))
    exp = d.get('ExpirationDate')
    now = datetime.datetime.now(datetime.timezone.utc).replace(tzinfo=None)
    print(int((exp - now).total_seconds()))
except Exception:
    print(0)
PY
}

# Delete the local provisioning profiles for this app (+ widget/tests) so that
# xcodebuild -allowProvisioningUpdates requests fresh 7-day profiles from Apple.
purge_local_profiles() {
  python3 - "$BUNDLE_ID" <<'PY' >>"$LOG_FILE" 2>&1
import glob, os, plistlib, subprocess, sys
bundle = sys.argv[1]
suffixes = (bundle, bundle + '.widget', bundle + '.uitests')
for p in glob.glob(os.path.expanduser('~/Library/Developer/Xcode/UserData/Provisioning Profiles/*.mobileprovision')):
    try:
        plist = plistlib.loads(subprocess.check_output(['security', 'cms', '-D', '-i', p], stderr=subprocess.DEVNULL))
    except Exception:
        continue
    name = plist.get('Name', '')
    if any(name.endswith(s) for s in suffixes):
        os.remove(p)
        print('removed profile:', os.path.basename(p), '|', name)
PY
}

DEVICE="$(resolve_device "${1:-}")"
if [ -z "$DEVICE" ]; then
  log "No paired iPhone/iPad found (USB or same Wi-Fi). Will retry next run."
  exit 1
fi
log "Device: $DEVICE | spec: $SPEC | bundle: $BUNDLE_ID"

REMAIN="$(profile_remaining_seconds)"
if [ "${FORCE:-0}" != "1" ] && [ "$REMAIN" -gt "$RENEW_THRESHOLD_SECONDS" ]; then
  log "Profile still valid for $((REMAIN / 3600))h — nothing to do."
  exit 0
fi
log "Profile remaining ${REMAIN}s (<= $((RENEW_THRESHOLD_SECONDS / 3600))h) — renewing."

# NOTE: regenerates MacroPulse.xcodeproj at the repo root from the local spec
# (project.local.yml). The committed canonical project (project.yml) can be restored
# afterwards with `git restore MacroPulse.xcodeproj`.
xcodegen generate --spec "$SPEC" >>"$LOG_FILE" 2>&1 || { log "ERROR: xcodegen failed (see $LOG_FILE)"; exit 1; }

purge_local_profiles

if ! xcodebuild -project MacroPulse.xcodeproj -scheme MacroPulse -configuration Debug \
    -destination "platform=iOS,id=$DEVICE" \
    -derivedDataPath "$DERIVED_DATA" \
    -allowProvisioningUpdates -allowProvisioningDeviceRegistration \
    build >>"$LOG_FILE" 2>&1; then
  log "ERROR: xcodebuild failed (see $LOG_FILE)"
  exit 1
fi

if ! xcrun devicectl device install app --device "$DEVICE" "$APP_PATH" >>"$LOG_FILE" 2>&1; then
  log "ERROR: devicectl install failed (see $LOG_FILE)"
  exit 1
fi

NEW_REMAIN="$(profile_remaining_seconds)"
log "Re-signed & reinstalled. New profile valid for $((NEW_REMAIN / 3600))h."
