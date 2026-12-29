-- Snacks picker for BibTeX citations (replaces telescope-bibtex)
local M = {}

M.config = {
	global_files = { "~/texmf/bibtex/bib/Zotero.bib" },
	format = "\\citet{%s}",
}

-- Read a {...} or "..." field value starting at position i
local function read_value(s, i)
	local open = s:sub(i, i)
	if open == '"' then
		local j = s:find('"', i + 1, true)
		return j and s:sub(i + 1, j - 1) or ""
	elseif open == "{" then
		local depth = 0
		for j = i, #s do
			local c = s:sub(j, j)
			if c == "{" then
				depth = depth + 1
			elseif c == "}" then
				depth = depth - 1
				if depth == 0 then
					return s:sub(i + 1, j - 1)
				end
			end
		end
		return s:sub(i + 1)
	end
	return s:match("^[%w_%-]+", i) or ""
end

local function field(entry, name)
	local i = entry:lower():find("%f[%w]" .. name .. "%s*=%s*")
	if not i then
		return ""
	end
	local start = entry:find("=", i, true) + 1
	start = entry:find("%S", start) or start
	return (read_value(entry, start):gsub("[{}]", ""):gsub("%s+", " "))
end

local function parse(path, items)
	local f = io.open(path, "r")
	if not f then
		return
	end
	local text = "\n" .. f:read("a")
	f:close()
	for entry in text:gmatch("\n%s*(@%w+%s*%b{})") do
		local kind, key = entry:match("^@(%w+)%s*{%s*([^,%s]+)")
		if key and not vim.tbl_contains({ "comment", "string", "preamble" }, kind:lower()) then
			local author, year, title = field(entry, "author"), field(entry, "year"), field(entry, "title")
			items[#items + 1] = {
				text = table.concat({ key, author, year, title }, " "),
				key = key,
				author = author,
				year = year,
				title = title,
				file = path,
				preview = { text = entry, ft = "bib" },
			}
		end
	end
end

local function bib_files()
	local files, seen = {}, {}
	local function add(p)
		p = vim.fs.normalize(vim.fn.expand(p))
		if not seen[p] and vim.uv.fs_stat(p) then
			seen[p] = true
			files[#files + 1] = p
		end
	end
	local dirs = { vim.fn.getcwd() }
	local bufdir = vim.fn.expand("%:p:h")
	if bufdir ~= "" then
		table.insert(dirs, 1, bufdir)
	end
	for _, dir in ipairs(dirs) do
		for _, p in ipairs(vim.fn.glob(dir .. "/*.bib", false, true)) do
			add(p)
		end
	end
	for _, p in ipairs(M.config.global_files) do
		add(p)
	end
	return files
end

function M.pick()
	local items = {}
	for _, path in ipairs(bib_files()) do
		parse(path, items)
	end
	if #items == 0 then
		vim.notify("No BibTeX entries found", vim.log.levels.WARN)
		return
	end
	Snacks.picker({
		title = "Citations",
		items = items,
		preview = "preview",
		format = function(item)
			return {
				{ item.key, "SnacksPickerLabel" },
				{ "  " },
				{ item.author ~= "" and item.author or "?", "SnacksPickerComment" },
				{ item.year ~= "" and (" (" .. item.year .. ")") or "", "SnacksPickerComment" },
				{ "  " .. item.title },
			}
		end,
		confirm = function(picker)
			local keys = vim.tbl_map(function(it)
				return it.key
			end, picker:selected({ fallback = true }))
			picker:close()
			if #keys > 0 then
				vim.schedule(function()
					vim.api.nvim_put({ M.config.format:format(table.concat(keys, ",")) }, "c", true, true)
				end)
			end
		end,
	})
end

return M
