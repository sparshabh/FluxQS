local variables = require("variables")

local mainMod = "SUPER"

-- Main Binds
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(variables.terminal))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(variables.fileManager))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(variables.menu))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(variables.browser))
hl.bind(mainMod .. " + ALT + C", hl.dsp.exec_cmd(variables.editor))
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(variables.bluetooth))
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd(variables.audioSettings))
hl.bind(mainMod .. " + ALT + L", hl.dsp.exec_cmd(variables.powermenu))
hl.bind(mainMod .. " + PRINT", hl.dsp.exec_cmd(variables.screenshotRegional))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(variables.randomWallpaper))

-- Main System Binds
local closeWindowBind = hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + M", hl.dsp.exit()) -- was exec_cmd("hyprctl dispatch 'hl.dsp.exit()'") — invalid, hl.dsp.exit() isn't a shell command
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit")) -- dwindle only

hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

for i = 1, 10 do
	local key = i % 10
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys -> Quickshell fnkeys IPC (KL89) + hardware fallback
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("qs ipc call fnkeys f3 && wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("qs ipc call fnkeys f2 && wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("qs ipc call fnkeys f4 && wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
	{ locked = true }
)
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind(
	"XF86MonBrightnessUp",
	hl.dsp.exec_cmd("qs ipc call fnkeys f6 && ddcutil --bus 12 --noverify --sleep-multiplier 0.2 setvcp 10 + 5"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86MonBrightnessDown",
	hl.dsp.exec_cmd("qs ipc call fnkeys f5 && ddcutil --bus 12 --noverify --sleep-multiplier 0.2 setvcp 10 - 5"),
	{ locked = true, repeating = true }
)
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("qs ipc call fnkeys f8 && playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("qs ipc call fnkeys f7 && playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("qs ipc call fnkeys f7 && playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
