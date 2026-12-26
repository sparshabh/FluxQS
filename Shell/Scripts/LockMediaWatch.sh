#!/usr/bin/env bash
set -u

CAPS_LED="/sys/class/leds/input3::capslock/brightness"
NUM_LED="/sys/class/leds/input3::numlock/brightness"

read_state() {
  local f="$1"
  if [ -r "$f" ]; then
    [ "$(cat "$f" 2>/dev/null || echo 0)" != "0" ] && echo 1 || echo 0
  else
    echo 0
  fi
}

prev_caps="$(read_state "$CAPS_LED")"
prev_num="$(read_state "$NUM_LED")"
init=0

while true; do
  cur_caps="$(read_state "$CAPS_LED")"
  cur_num="$(read_state "$NUM_LED")"

  if [ "$init" -eq 0 ]; then
    init=1
    prev_caps="$cur_caps"
    prev_num="$cur_num"
  elif [ "$cur_caps" != "$prev_caps" ] || [ "$cur_num" != "$prev_num" ]; then
    changed="caps"
    [ "$cur_num" != "$prev_num" ] && changed="num"
    printf "{\"type\":\"lock\",\"changed\":\"%s\",\"caps\":%s,\"num\":%s}\n" \
      "$changed" \
      "$([ "$cur_caps" -eq 1 ] && echo true || echo false)" \
      "$([ "$cur_num" -eq 1 ] && echo true || echo false)"
    prev_caps="$cur_caps"
    prev_num="$cur_num"
  fi
  sleep 0.2
done
