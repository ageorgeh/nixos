return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	build = ":TSUpdate",
	lazy = false,
	config = function()
		local ts = require("nvim-treesitter")
		vim.api.nvim_create_autocmd("User", {
			pattern = "TSUpdate",
			callback = function()
				require("nvim-treesitter.parsers").svelte = {
					install_info = {
						url = "https://github.com/ageorgeh/tree-sitter-svelte",
						revision = "master",
						queries = "queries",
					},
				}
			end,
		})

		vim.treesitter.language.register("svelte", "svx")
		local available
		vim.api.nvim_create_autocmd("FileType", {
			callback = function(ev)
				local buf = ev.buf
				local lang = vim.treesitter.language.get_lang(ev.match)
				if not lang or vim.bo[buf].buftype ~= "" then
					return
				end
				local function start()
					if not vim.api.nvim_buf_is_loaded(buf) or vim.bo[buf].filetype ~= ev.match then
						return
					end
					vim.treesitter.start(buf, lang)
					if vim.treesitter.query.get(lang, "indents") then
						vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
					end
				end
				if vim.treesitter.language.add(lang) then
					start()
				else
					available = available or ts.get_available()
					if vim.tbl_contains(available, lang) then
						ts.install({ lang }):await(function()
							if vim.treesitter.language.add(lang) then
								start()
							end
						end)
					end
				end
			end,
		})
	end,
}
