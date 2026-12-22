#!/usr/bin/env bash

# Toggle the Quickshell daemon (`qs`): stop it if running, otherwise start it
# detached so it survives the terminal that launched it.
if pgrep -x "qs" > /dev/null; then
    pkill -x "qs"
else
    setsid qs -d >/dev/null 2>&1 < /dev/null &
fi
