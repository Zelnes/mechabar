#!/usr/bin/env bash
# Toggle Bluetooth headset audio focus using suspend-sink

# Find Bluetooth sink ID/name
get_bluez_sink_id() {
    pactl list sinks short | awk '/bluez/ {print $2; exit}'
}

# Find Bluetooth card
get_bluez_card() {
    pactl list cards short | awk '/bluez/ {print $2; exit}'
}

# Move all playing streams to the sink
move_streams_to_sink() {
    local sink_id="$1"
    pactl list sink-inputs short | awk '{print $1}' | while read -r stream; do
        pactl move-sink-input "$stream" "$sink_id" 2>/dev/null
    done
}

# Main toggle function
force_bt_focus() {
    local sink_id=$(get_bluez_sink_id)
    local card=$(get_bluez_card)

    if [ -z "$sink_id" ]; then
        notify-send "Bluetooth Audio" "No Bluetooth device connected" -i audio-headset
        exit 1
    fi

    # Force A2DP stereo profile (high-quality music mode)
    if [ -n "$card" ]; then
        pactl set-card-profile "$card" a2dp-sink 2>/dev/null || \
        pactl set-card-profile "$card" a2dp_sink 2>/dev/null || \
        pactl set-card-profile "$card" "a2dp-sink-sbc" 2>/dev/null
    fi

    # Suspend and resume to force reconnection
    pactl suspend-sink "$sink_id" 1
    sleep 0.3
    pactl suspend-sink "$sink_id" 0

    # Set as default sink
    pactl set-default-sink "$sink_id"

    # Move all active streams to force stereo reconnection
    sleep 0.2
    move_streams_to_sink "$sink_id"

    notify-send "Bluetooth Audio" "Focus switched to headset (A2DP)" -i audio-headset
}

force_bt_focus

