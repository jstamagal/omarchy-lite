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

return {
	-- Listed by all-themes.lua for Omarchy 3; no theme uses it and its repo is gone.
	{ "gthelding/monokai-pro.nvim", enabled = false },

	-- Most themes paint INSERT green whatever they look like. Use the accent for
	-- NORMAL and the first colour that stands apart from it for INSERT.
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
				for _, name in ipairs({ "cyan", "magenta", "orange", "green", "foreground" }) do
					if colors[name] and distance(colors[name], colors.accent) > 120 then
						paint("insert", colors[name])
						break
					end
				end
				return theme
			end
		end,
	},
}
