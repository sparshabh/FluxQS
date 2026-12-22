local colors = require("colors")

hl.config({
	general = {
		gaps_in = 5,
		gaps_out = 15,
		border_size = 1,
		col = {
			active_border = colors.primary,
			inactive_border = colors.outline_variant,
		},
		resize_on_border = true,
		allow_tearing = false,
		layout = "dwindle",
	},

	decoration = {
		rounding = 15,
		rounding_power = 2,
		active_opacity = 1.0,
		inactive_opacity = 1.0,
		shadow = {
			enabled = true,
			range = 4,
			render_power = 3,
			color = 0xee1a1a1a,
		},
		blur = {
			enabled = true,
			size = 6,
			passes = 3,
			vibrancy = 0.1696,
			new_optimizations = true,
		},
	},
})
