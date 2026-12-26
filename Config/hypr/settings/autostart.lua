local variables = require("variables")

local function shQuote(s)
	return "'" .. tostring(s):gsub("'", "'\\''") .. "'"
end

local home = os.getenv("HOME") or "/home/sparsha"
local launcher = home .. "/.config/hypr/scripts/autostart.sh"

hl.on("hyprland.start", function()
	-- Cursors (safe to apply immediately)
	hl.exec_cmd("hyprctl setcursor " .. variables.cursorTheme .. " " .. variables.cursorSize)
	hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-theme " .. variables.cursorTheme)
	hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-size " .. variables.cursorSize)

	-- Run the login launcher from a file so shell operators, variables and quotes
	-- are not re-parsed by an outer `sh -c` wrapper. Detach it so login never waits
	-- for the daemon reset, IPC polling, or session helpers.
	hl.exec_cmd("setsid -f sh " .. shQuote(launcher))
end)
