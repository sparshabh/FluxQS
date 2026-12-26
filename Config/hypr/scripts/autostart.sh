#!/bin/sh
# Hyprland login autostart: wallpaper daemon -> Quickshell -> startup IPC -> session helpers.

sock="${XDG_RUNTIME_DIR:-/run/user/1000}/${WAYLAND_DISPLAY:-wayland-1}-awww-daemon.sock"

# Autoconnect trusted Bluetooth devices in the background. Every call is bounded
# by timeout so missing adapters/devices or out-of-range peripherals never block login.
if command -v bluetoothctl >/dev/null 2>&1; then
	setsid -f sh -c '
		command -v bluetoothctl >/dev/null 2>&1 || exit 0
		timeout 5 bluetoothctl power on >/dev/null 2>&1 || true
		timeout 5 bluetoothctl devices Trusted 2>/dev/null | while read -r _ mac _; do
			[ -n "$mac" ] || continue
			timeout 5 bluetoothctl connect "$mac" >/dev/null 2>&1 || true
		done
	' >/dev/null 2>&1
fi

# Start/repair awww-daemon only when its IPC is not answering. A previous
# session can leave a stale socket behind, so remove it after the old process exits.
if ! awww query >/dev/null 2>&1; then
	pkill -x awww-daemon 2>/dev/null || true
	i=0
	while [ "$i" -lt 20 ] && pgrep -x awww-daemon >/dev/null 2>&1; do
		sleep 0.1
		i=$((i + 1))
	done
	pkill -9 -x awww-daemon 2>/dev/null || true
	rm -f "$sock"
	setsid -f awww-daemon >/tmp/awwwd.log 2>&1 || true
	i=0
	while [ "$i" -lt 30 ]; do
		awww query >/dev/null 2>&1 && break
		sleep 0.1
		i=$((i + 1))
	done
fi

setsid -f qs -d -p /home/sparsha/.config/quickshell >/tmp/qs.log 2>&1

# Session helpers run detached and independently of the startup ceremony.
# Use bracket patterns so `pgrep -f` cannot match this script's own command line.
pgrep -f '[g]nome-keyring-daemon' >/dev/null 2>&1 ||
	setsid -f gnome-keyring-daemon --start --components=secrets >/dev/null 2>&1

if [ -x /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 ]; then
	pgrep -f '[p]olkit-gnome-authentication-agent-1' >/dev/null 2>&1 ||
		setsid -f /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 >/dev/null 2>&1
fi

pgrep -f '[w]l-paste --type text --watch cliphist' >/dev/null 2>&1 ||
	setsid -f wl-paste --type text --watch cliphist store >/dev/null 2>&1
pgrep -f '[w]l-paste --type image --watch cliphist' >/dev/null 2>&1 ||
	setsid -f wl-paste --type image --watch cliphist store >/dev/null 2>&1

setsid -f trash-empty 30 >/dev/null 2>&1
pgrep -x mpris-proxy >/dev/null 2>&1 ||
	setsid -f mpris-proxy >/dev/null 2>&1

# Wait for the Quickshell IPC server, then trigger the ceremony immediately.
# Beat pacing (audio -> wallpaper/Matugen -> fade) is owned by Startup.qml.
i=0
while [ "$i" -lt 40 ]; do
	qs ipc show >/dev/null 2>&1 && break
	sleep 0.25
	i=$((i + 1))
done

i=0
while [ "$i" -lt 20 ]; do
	qs ipc call startup run >/dev/null 2>&1 && break
	sleep 0.25
	i=$((i + 1))
done

# Bounded to the same 15s as the ceremony's own safety timer.
i=0
while [ "$i" -lt 60 ]; do
	out=$(qs ipc call startup isDone 2>/dev/null | tr -d '"')
	[ "$out" = "1" ] && break
	sleep 0.25
	i=$((i + 1))
done
