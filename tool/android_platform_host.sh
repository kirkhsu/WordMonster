#!/usr/bin/env bash
# Host side of integration_test/android_platform_test.dart.
# Grants the notification permission once the app is installed, then
# screenshots and dismisses the share sheet and the document picker.
#
# Usage: tool/android_platform_host.sh <adb serial> <screenshot dir> [backup file name]
# Start it in the background before `flutter test ... -d <serial>`.
# With a backup file name, that file is put in Download and picked in the
# document picker instead of cancelling it (pass the same name to the test
# with --dart-define=PICK_BACKUP=<name>).
set -u

SERIAL="${1:?adb serial required}"
SHOT_DIR="${2:?screenshot dir required}"
ADB="${ADB:-adb}"
PKG="com.kirkhsu.wordmonster"
PICK_NAME="${3:-}"

adb_s() { "$ADB" -s "$SERIAL" "$@"; }

# Waits until the resumed activity matches the pattern (120 s).
wait_activity() {
	local pattern="$1"
	for _ in $(seq 1 240); do
		if adb_s shell dumpsys activity activities 2>/dev/null | grep -E "topResumedActivity|ResumedActivity:" | grep -qiE "$pattern"; then
			return 0
		fi
		sleep 0.5
	done
	return 1
}

capture_and_dismiss() {
	local name="$1"
	sleep 2
	adb_s exec-out screencap -p > "$SHOT_DIR/$name.png"
	adb_s shell input keyevent KEYCODE_BACK
	echo "host: captured and dismissed $name"
}

# Taps the first on-screen element whose text is exactly $1.
tap_text() {
	local bounds
	adb_s shell uiautomator dump /data/local/tmp/ui.xml >/dev/null 2>&1
	bounds=$(adb_s shell cat /data/local/tmp/ui.xml | tr '>' '\n' | grep -F "text=\"$1\"" | head -1 | sed -E 's/.*bounds="\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\]".*/\1 \2 \3 \4/')
	[ -n "$bounds" ] || return 1
	set -- $bounds
	adb_s shell input tap $(( ($1 + $3) / 2 )) $(( ($2 + $4) / 2 ))
}

mkdir -p "$SHOT_DIR"

if [ -n "$PICK_NAME" ]; then
	# Minimal zip (end-of-central-directory record only)
	{ printf 'PK\005\006'; head -c 18 /dev/zero; } > "$SHOT_DIR/$PICK_NAME"
	adb_s push "$SHOT_DIR/$PICK_NAME" "/sdcard/Download/$PICK_NAME" >/dev/null
	adb_s shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d "file:///sdcard/Download/$PICK_NAME" >/dev/null
	adb_s shell content call --uri content://media/external/file --method scan_volume --arg external_primary >/dev/null 2>&1
fi

for _ in $(seq 1 600); do
	adb_s shell pm list packages 2>/dev/null | grep -q "package:$PKG\$" && break
	sleep 0.5
done
adb_s shell pm grant "$PKG" android.permission.POST_NOTIFICATIONS && echo "host: notification permission granted"

if wait_activity "intentresolver|ChooserActivity|ResolverActivity"; then
	capture_and_dismiss share_sheet
else
	echo "host: share sheet did not appear"
fi

if wait_activity "documentsui"; then
	if [ -n "$PICK_NAME" ]; then
		sleep 2
		adb_s exec-out screencap -p > "$SHOT_DIR/document_picker_pick.png"
		if tap_text "$PICK_NAME"; then
			echo "host: picked $PICK_NAME"
		else
			echo "host: $PICK_NAME not listed in the picker"
			adb_s shell input keyevent KEYCODE_BACK
		fi
	else
		capture_and_dismiss document_picker
	fi
else
	echo "host: document picker did not appear"
fi
