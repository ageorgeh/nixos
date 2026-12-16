-- Run fixes in order before Conform formats the same buffer and Vim writes it once.
local function fix(buf, server, command)
	local client = vim.lsp.get_clients({ bufnr = buf, name = server })[1]
	if not client then
		return
	end
	local doc = { uri = vim.uri_from_bufnr(buf) }
	if server == "eslint" then
		doc.version = vim.lsp.util.buf_versions[buf]
	end
	local result, err = client:request_sync("workspace/executeCommand", {
		command = command,
		arguments = { doc },
	}, 1500, buf)
	if not result or result.err then
		vim.notify(
			server .. " fix failed: " .. (err or (result and result.err.message) or "no response"),
			vim.log.levels.WARN
		)
	end
end

return {
	"stevearc/conform.nvim",
	lazy = false,
	dependencies = { "neovim/nvim-lspconfig" },
	cmd = "ConformInfo",
	opts = function()
		local by_ft = {
			lua = { "stylua" },
			python = { "isort", "black" },
			svx = { "svx_split_formatter", lsp_format = "never" },
		}
		for _, ft in ipairs(vim.lsp.config.oxfmt.filetypes) do
			by_ft[ft] = { "oxfmt", lsp_format = "fallback", name = "oxfmt" }
		end
		return {
			formatters_by_ft = by_ft,
			default_format_opts = { lsp_format = "fallback" },
			format_on_save = function(buf)
				fix(buf, "oxlint", "oxc.fixAll")
				fix(buf, "eslint", "eslint.applyAllFixes")
				return { timeout_ms = 1500 }
			end,
			formatters = {
				-- Use the CLI in configured projects, even while the server starts.
				oxfmt = { require_cwd = true },
				svx_split_formatter = {
					command = "bun",
					args = { vim.fn.stdpath("config") .. "/scripts/format_md_svelte.ts", "$FILENAME" },
					stdin = true,
				},
			},
		}
	end,
	init = function()
		vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
	end,
}
