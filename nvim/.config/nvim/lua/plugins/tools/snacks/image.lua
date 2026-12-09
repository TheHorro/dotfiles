local M = {}

M.image = {
	enabled = true,
	formats = {
		"png",
		"jpg",
		"jpeg",
		"gif",
		"bmp",
		"webp",
		"tiff",
		"heic",
		"avif",
		"mp4",
		"mov",
		"avi",
		"mkv",
		"webm",
		"pdf",
		"icns",
	},
	force_render = false,
	doc = {
		enabled = true,
		inline = true,
		float = true,
		max_width = 80,
		max_height = 40,
		render_patterns = {
			latex = {
				"\\\\includegraphics%s*%[[^%]]*%]%s*{([^}]*)}",
				"\\\\includegraphics%s*{([^}]*)}",
			},
		},
		conceal = true,
		-- conceal = function(lang, type)
		-- 	return type == "math"
		-- end,
	},
	wo = {
		wrap = false,
		number = false,
		relativenumber = false,
		cursorcolumn = false,
		signcolumn = "no",
		foldcolumn = "0",
		list = false,
		spell = false,
		statuscolumn = "",
	},
	icons = { math = "󰪚 ", chart = "󰄧 ", image = " " },
	---@class snacks.image.convert.Config
	convert = {
		notify = false, -- show a notification on error
		---@type snacks.image.args
		mermaid = function()
			local theme = vim.o.background == "light" and "neutral" or "dark"
			return { "-i", "{src}", "-o", "{file}", "-b", "transparent", "-t", theme, "-s", "{scale}" }
		end,
		---@type table<string,snacks.image.args>
		magick = {
			default = { "{src}[0]", "-scale", "1920x1080>" }, -- default for raster images
			vector = { "-density", 192, "{src}[{page}]" }, -- used by vector images like svg
			math = { "-density", 192, "{src}[{page}]", "-trim" },
			pdf = { "-density", 192, "{src}[{page}]", "-background", "white", "-alpha", "remove", "-trim" },
		},
	},
	math = {
		enabled = true,
		typst = {
			tpl = [[
      #set page(width: auto, height: auto, margin: (x: 2pt, y: 2pt))
      #show math.equation.where(block: false): set text(top-edge: "bounds", bottom-edge: "bounds")
      #set text(size: 12pt, fill: rgb("${color}"))
      ${header}
      ${content}]],
		},
		latex = {
			font_size = "Large", -- see https://www.sascha-frank.com/latex-font-size.html
			-- for latex documents, the doc packages are included automatically,
			-- but you can add more packages here. Useful for markdown documents.
			packages = { "amsmath", "amssymb", "amsfonts", "amscd", "mathtools" },
			tpl = [[
        \documentclass[preview,border=1pt,varwidth,50pt]{standalone}
        \usepackage{${packages}}
        \begin{document}
        ${header}
        { \${font_size} \selectfont
          \color[HTML]{${color}}
        ${content}}
        \end{document}]],
		},
	},
}

return M
