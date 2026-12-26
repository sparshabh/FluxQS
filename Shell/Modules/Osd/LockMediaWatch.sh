#!/usr/bin/env bash
prev=""
while true; do
  caps=0; num=0
  for f in /sys/class/leds/*::capslock/brightness; do [ -r "$f" ] && [ "$(cat "$f" 2>/dev/null)" != "0" ] && caps=1 && break; done
  for f in /sys/class/leds/*::numlock/brightness; do [ -r "$f" ] && [ "$(cat "$f" 2>/dev/null)" != "0" ] && num=1 && break; done
  media=""
  cur="${caps}|${num}|${media}"
  if [ "$cur" != "$prev" ]; then
    printf "%s\n" "$cur"
    prev="$cur"
  fi
  sleep 0.4
done
