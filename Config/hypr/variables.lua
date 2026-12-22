return {
	-- Main Apps
	terminal = "kitty",
	browser = "firefox",
	editor = "codium",
	fileManager = "nautilus -w",
	menu = "rofi -show drun",

	-- Cursor
	cursorTheme = "Bibata-Modern-Ice",
	cursorSize = 20,

	-- Resources
	wallpaper = "$HOME/Pictures/Wallpapers/Reflection.jpg",
	randomWallpaper = "~/.config/hypr/scripts/random_wallpaper.sh",

	-- System Apps
	screenshotRegional = "hyprshot -m region -o ~/Pictures/Screenshots/",
	audioSettings = "pavucontrol",
	bluetooth = "blueman-manager",
	powermenu = "wlogout -b 5",
}
