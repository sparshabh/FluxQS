local variables = require("variables")

hl.on("hyprland.start", function()
	-- Wallpaper and Matugen Colors
	hl.exec_cmd("~/.config/hypr/scripts/wallpaper.sh " .. variables.wallpaper)

	-- Quickshell
	hl.exec_cmd("sleep 4 && qs -d")

	-- Cursors
	hl.exec_cmd("hyprctl setcursor " .. variables.cursorTheme .. " " .. variables.cursorSize)
	hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-theme " .. variables.cursorTheme)
	hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-size " .. variables.cursorSize)

	-- Keyring and Authentication
	hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
	hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")

	-- Clipboard history
	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")

	-- Hypridle
	--	hl.exec_cmd("hypridle &")

	-- Auto delete trash 30 days old
	hl.exec_cmd("trash-empty 30")

	-- Forward bluetooth media commands to MPRIS
	hl.exec_cmd("mpris-proxy")
end)
