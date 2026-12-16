-- Native PNG overlay. Snacks still handles file buffers, conversions and Markdown.
local preview
local function close()
	if preview then
		vim.ui.img.del(preview)
		preview = nil
	end
end

local function show(opts)
	if preview then
		close()
		if opts.args == "" then
			return
		end
	end
	local path = opts.fargs[1] or vim.api.nvim_buf_get_name(0)
	local file, err = io.open(path, "rb")
	if not file then
		return vim.notify(err, vim.log.levels.WARN)
	end
	local header = file:read(24)
	if not header or #header < 24 or header:sub(1, 8) ~= "\137PNG\r\n\26\n" then
		file:close()
		return vim.notify("ImagePreview requires a PNG file", vim.log.levels.WARN)
	end
	local data = header .. file:read("*a")
	file:close()
	if vim.ui.img._supported and not vim.ui.img._supported() then
		return vim.notify("Terminal did not confirm Kitty graphics support", vim.log.levels.WARN)
	end
	local function dimension(i)
		local a, b, c, d = header:byte(i, i + 3)
		return ((a * 256 + b) * 256 + c) * 256 + d
	end
	-- Estimate two pixels vertically per horizontal pixel in a terminal cell.
	local width = math.min(
		math.floor(vim.o.columns * 0.8),
		math.floor(vim.o.lines * 1.6 * dimension(17) / math.max(1, dimension(21)))
	)
	preview = vim.ui.img.set(
		data,
		{ row = 2, col = math.floor((vim.o.columns - width) / 2) + 1, width = math.max(1, width), zindex = 1 }
	)
end

return {
	"folke/snacks.nvim",
	priority = 1000,
	lazy = false,
	opts = { image = {}, terminal = {}, notifier = {} },
	init = function()
		vim.api.nvim_create_user_command(
			"ImagePreview",
			show,
			{ nargs = "?", complete = "file", desc = "Toggle native PNG preview" }
		)
		vim.api.nvim_create_autocmd({ "BufLeave", "WinLeave", "VimResized", "InsertEnter", "CursorMoved" }, {
			callback = close,
		})
	end,
}
