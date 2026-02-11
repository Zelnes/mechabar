#!/usr/bin/env bash

set -x

common_args=(
  -i mghesh@yseop.com
  -c ~/.config/i3-agenda/google_credentials.json
  --today # I'm only interested in today's agenda
)

i3_agenda() {
  command /home/mghesh/.nix-profile/bin/i3-agenda "${common_args[@]}" "$@"
}

case "$1" in
  full)
    i3_agenda --print-all --format waybar
    ;;
  update)
    i3_agenda --update
    ;;
  open-link)
    i3_agenda --open-link
    ;;
esac
