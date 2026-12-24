-- Added by omarchy-lite to Omarchy's Neovim setup; overwritten by its update.

-- The current theme's colours, read again each time the status line is built.
local function palette()
	local colors = {}
	local file = io.open(vim.fn.expand("~/.local/state/omarchy/current/theme/colors.toml"))
	if file then
		for line in file:lines() do
			local key, value = line:match('^([%w_]+)%s*=%s*"(#%x%x%x%x%x%x)"')
			if key then
				colors[key] = value
			end
		end
		file:close()
	end
	return colors
end

local function distance(a, b)
	local sum = 0
	for i = 2, 6, 2 do
		sum = sum + math.abs(tonumber(a:sub(i, i + 1), 16) - tonumber(b:sub(i, i + 1), 16))
	end
	return sum
end

-- Whether a colour looks green or teal: hue 70 to 195, unless nearly grey.
local function greenish(color)
	local r, g, b = tonumber(color:sub(2, 3), 16), tonumber(color:sub(4, 5), 16), tonumber(color:sub(6, 7), 16)
	local high, low = math.max(r, g, b), math.min(r, g, b)
	if high - low < 25 or r == high and g < high then
		return false
	end
	local hue = g == high and 60 * (2 + (b - r) / (high - low)) or 60 * (4 + (r - g) / (high - low))
	return hue >= 70 and hue <= 195
end

return {
	-- Listed by all-themes.lua for Omarchy 3; no theme uses it and its repo is gone.
	{ "gthelding/monokai-pro.nvim", enabled = false },

	-- Most themes paint INSERT green whatever they look like. Use the accent for
	-- NORMAL and, for INSERT, the first colour that stands apart from it and is not
	-- green or teal.
	{
		"nvim-lualine/lualine.nvim",
		opts = function(_, opts)
			local build = opts.options.theme
			opts.options.theme = function()
				local theme = type(build) == "function" and build() or require("lualine.utils.loader").load_theme("auto")
				local colors = palette()
				if not (colors.accent and colors.background) then
					return theme
				end
				local function paint(mode, color)
					theme[mode] = theme[mode] or {}
					theme[mode].a = { bg = color, fg = colors.background, gui = "bold" }
					theme[mode].b = { bg = "None", fg = color }
				end
				paint("normal", colors.accent)
				for _, name in ipairs({ "blue", "magenta", "cyan", "orange", "yellow", "green", "red", "foreground" }) do
					if colors[name] and not greenish(colors[name]) and distance(colors[name], colors.accent) > 100 then
						paint("insert", colors[name])
						break
					end
				end
				return theme
			end
		end,
	},
}
