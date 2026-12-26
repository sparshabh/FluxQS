return {
	-- Main Apps
	terminal = "kitty",
	browser = "firefox",
	editor = "codium",
	fileManager = "nautilus -w",
	menu = "qs ipc call launcher toggle",

	-- Cursor
	cursorTheme = "Bibata-Modern-Ice",
	cursorSize = 20,

	-- Resources
	bootup = "~/.config/Hydrogen/Scripts/boot.sh",
	randomWallpaper = "~/.config/hypr/scripts/random_wallpaper.sh",

	-- System Apps
	screenshotRegional = "hyprshot -m region -o ~/Pictures/Screenshots/",
	audioSettings = "pavucontrol",
	bluetooth = "blueman-manager",
	powermenu = "wlogout -b 5",
}
