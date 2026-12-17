require("config.pack").add("neovim/nvim-lspconfig")

local function find_oxlint(dir)
	local modules = vim.fs.find(function(name, path)
		return name == "node_modules" and vim.fn.executable(vim.fs.joinpath(path, name, ".bin/oxlint")) == 1
	end, { path = dir, upward = true })[1]
	if modules then
		return vim.fs.joinpath(modules, ".bin/oxlint"), vim.fs.dirname(modules)
	end
end

local servers = {
	cssls = {},
	gopls = {},
	oxlint = {
		filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
		root_dir = function(bufnr, on_dir)
			local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
			local _, install_dir = find_oxlint(dir)
			if not install_dir then
				return
			end
			local config = vim.fs.find(function(name)
				return name == ".oxlintrc.json"
					or name == ".oxlintrc.jsonc"
					or name:match("^oxlint%.config%.[cm]?[jt]s$")
			end, { path = dir, upward = true, stop = install_dir, type = "file" })[1]
			on_dir(config and vim.fs.dirname(config) or install_dir)
		end,
		cmd = function(dispatchers, config)
			local command = assert(find_oxlint(config.root_dir), "Project-local oxlint not found")
			return vim.lsp.rpc.start({ command, "--lsp" }, dispatchers, { cwd = config.root_dir })
		end,
	},
	rust_analyzer = {
		settings = {
			["rust-analyzer"] = {
				check = { command = "clippy" },
			},
		},
	},
	tsc = {
		cmd = function(dispatchers, config)
			local cmd
			if config.root_dir then
				for _, name in ipairs({ "tsrs", "tsc" }) do
					local local_cmd = vim.fs.joinpath(config.root_dir, "node_modules/.bin", name)
					if vim.fn.executable(local_cmd) == 1 then
						cmd = local_cmd
						break
					end
				end
			end
			cmd = cmd or (vim.fn.executable("tsrs") == 1 and "tsrs" or "tsc")
			return vim.lsp.rpc.start({ cmd, "--lsp", "--stdio" }, dispatchers)
		end,
	},
	tailwindcss = {},
	typos_lsp = {},
	lua_ls = {
		on_init = function(client)
			client.server_capabilities.documentFormattingProvider = false

			if client.workspace_folders then
				local path = client.workspace_folders[1].name
				if
					path ~= vim.fn.stdpath("config")
					and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
				then
					return
				end
			end

			client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
				runtime = {
					version = "LuaJIT",
					path = { "lua/?.lua", "lua/?/init.lua" },
				},
				workspace = {
					checkThirdParty = false,
					library = vim.tbl_extend("force", vim.api.nvim_get_runtime_file("", true), {
						"${3rd}/luv/library",
						"${3rd}/busted/library",
					}),
				},
			})
		end,
		settings = {
			Lua = {
				format = { enable = false },
			},
		},
	},
}

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("lsp-highlight", { clear = true }),
	callback = function(event)
		local client = vim.lsp.get_client_by_id(event.data.client_id)
		if not client or not client:supports_method("textDocument/documentHighlight", event.buf) then
			return
		end

		local group = vim.api.nvim_create_augroup("lsp-highlight-buffer", { clear = false })
		vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
			buffer = event.buf,
			group = group,
			callback = vim.lsp.buf.document_highlight,
		})
		vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
			buffer = event.buf,
			group = group,
			callback = vim.lsp.buf.clear_references,
		})
		vim.api.nvim_create_autocmd("LspDetach", {
			buffer = event.buf,
			once = true,
			callback = function(detach_event)
				vim.lsp.buf.clear_references()
				vim.api.nvim_clear_autocmds({ group = group, buffer = detach_event.buf })
			end,
		})
	end,
})

for name, server in pairs(servers) do
	vim.lsp.config(name, server)
	vim.lsp.enable(name)
end
