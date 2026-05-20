#!/usr/bin/env bash
#
# Waybar custom idle inhibitor module.
#
# Outputs JSON reflecting real inhibit state:
#   - manual : user toggled inhibitor on
#   - audio  : audio is playing (SwayAudioIdleInhibit is active)
#   - idle   : not inhibited
#
# On click: toggles the manual Wayland idle inhibitor.
#
# Requirements:
#   - sway-audio-idle-inhibit (auto-inhibits when audio plays)
#   - wayland-idle-inhibit    (daemon for manual inhibitor)
#   - python3-pywayland        (used by wayland-idle-inhibit)
#   - pactl                   (for audio state detection)

PID_FILE="/tmp/idle-inhibit-manual.pid"
DAEMON="${HOME}/.local/bin/wayland-idle-inhibit"

# Icons (Nerd Font)
ICON_INHIBITED="󰈈"   # same as idle_inhibitor activated
ICON_IDLE="󰈉"        # same as idle_inhibitor deactivated

is_manual_active() {
	[[ -f "$PID_FILE" ]] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null
}

is_audio_active() {
	# Check if any PipeWire/PulseAudio sink input is in RUNNING state
	pactl list sink-inputs 2>/dev/null | grep -q "RUNNING"
}

start_manual() {
	"$DAEMON" &
	echo $! >"$PID_FILE"
}

stop_manual() {
	if is_manual_active; then
		kill "$(cat "$PID_FILE")" 2>/dev/null || true
	fi
	rm -f "$PID_FILE"
}

toggle_manual() {
	if is_manual_active; then
		stop_manual
	else
		start_manual
	fi
}

# ─── CLI dispatch ──────────────────────────────────────────────────────────────

case "${1:-}" in
	toggle)
		toggle_manual
		exit 0
		;;
esac

# ─── Output JSON for waybar ───────────────────────────────────────────────────

if is_manual_active; then
	printf '{"text":"%s","tooltip":"Idle inhibited (manual)","class":"manual"}\n' "$ICON_INHIBITED"
elif is_audio_active; then
	printf '{"text":"%s","tooltip":"Idle inhibited (audio playing)","class":"audio"}\n' "$ICON_INHIBITED"
else
	printf '{"text":"%s","tooltip":"Idle: not inhibited","class":"idle"}\n' "$ICON_IDLE"
fi
