local vs = require("utils.vscode.settings")
local locks = { "bun.lock", "bun.lockb", "package-lock.json", "pnpm-lock.yaml", "yarn.lock" }

-- nvim-lspconfig probes tsc/tsgo before starting. tsrs works independently.
if vim.fn.executable("tsrs") == 1 then
	vim.lsp.config("tsc", {
		cmd = { "tsrs", "--lsp", "--stdio" },
		root_dir = function(buf, start)
			local root = vim.fs.root(buf, { locks, ".git" }) or vim.fn.getcwd()
			local deno = vim.fs.root(buf, { "deno.json", "deno.jsonc", "deno.lock" })
			if not deno or #deno < #root then
				start(root)
			end
		end,
	})
end

vim.lsp.config("svelte", {
	filetypes = { "svelte", "svx" },
	cmd = function(dispatchers, config)
		local root = config.root_dir or vim.fn.getcwd()
		local args = vs.get(vs.load(root), "svelte.language-server.runtime-args")
		local bin = vim.fs.joinpath(root, "node_modules/.bin/svelteserver")
		local opts = { cwd = root }
		if args then
			opts.env = { NODE_OPTIONS = type(args) == "table" and table.concat(args, " ") or args }
		end
		return vim.lsp.rpc.start(
			{ vim.fn.executable(bin) == 1 and bin or "svelteserver", "--stdio" },
			dispatchers,
			opts
		)
	end,
})

local tailwind_init = vim.lsp.config.tailwindcss.before_init
vim.lsp.config("tailwindcss", {
	capabilities = { workspace = { didChangeWatchedFiles = { dynamicRegistration = false } } },
	root_dir = function(buf, start)
		local root = vim.fs.root(buf, { locks })
		if root then
			start(root)
		end
	end,
	before_init = function(params, config)
		if tailwind_init then
			tailwind_init(params, config)
		end
		local file = vs.get(vs.load(config.root_dir), "tailwindCSS.experimental.configFile")
		if file then
			config.settings.tailwindCSS.experimental = { configFile = file }
		end
	end,
	settings = {
		tailwindCSS = {
			validate = true,
			classAttributes = { "class", "className", "class:list", "classList", "ngClass", "imgClass" },
		},
	},
})

vim.lsp.config("nixd", {
	root_markers = { "flake.nix", ".git" },
	settings = { nixd = { formatting = { command = { "nixfmt" } } } },
})
vim.lsp.config("jsonls", {
	settings = { json = { schemas = require("schemastore").json.schemas(), validate = { enable = true } } },
})
vim.lsp.config("oxlint", {
	filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
})

-- Document colors have caused errors on server restart.
vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(ev)
		vim.lsp.document_color.enable(false, { bufnr = ev.buf })
	end,
})

vim.lsp.enable({
	"lua_ls",
	"svelte",
	"tsc",
	"tailwindcss",
	"nixd",
	"tombi",
	"jsonls",
	"bashls",
	"glsl_analyzer",
	"gopls",
	"eslint",
	"oxlint",
	"oxfmt",
	"actionsls",
	"tinymist",
})
