---@type vim.lsp.Config
return {
	cmd = function(dispatchers, config)
		local cmd = "vtsls"
		local root_dir = config and config.root_dir

		if root_dir then
			local local_cmd = vim.fs.joinpath(root_dir, "node_modules/.bin", cmd)
			if vim.fn.executable(local_cmd) == 1 then
				cmd = local_cmd
			end
		end

		---@diagnostic disable-next-line: redundant-parameter
		return vim.lsp.rpc.start({ cmd, "--stdio" }, dispatchers)
	end,
	init_options = {
		hostInfo = "neovim",
	},
	filetypes = {
		"javascript",
		"javascriptreact",
		"typescript",
		"typescriptreact",
	},
	settings = {
		vtsls = {
			autoUseWorkspaceTsdk = true,
			typescript = {
				preferences = {
					preferTypeOnlyAutoImports = true,
				},
				format = {
					insertSpaceAfterOpeningAndBeforeClosingJsxExpressionBraces = true,
				},
				inlayHints = {
					parameterNames = {
						enabled = "all",
					},
					functionLikeReturnTypes = {
						enabled = true,
					},
				},
				tsserver = {
					experimental = {
						enableProjectDiagnostics = true,
					},
				},
				preferGoToSourceDefinition = true,
			},
			javascript = {
				format = {
					insertSpaceAfterOpeningAndBeforeClosingJsxExpressionBraces = true,
				},
				inlayHints = {
					parameterNames = {
						enabled = "all",
					},
				},
				preferGoToSourceDefinition = true,
			},
		},
	},
	root_dir = function(bufnr, on_dir)
		-- The project root is where the LSP can be started from
		-- As stated in the documentation above, this LSP supports monorepos and simple projects.
		-- We select then from the project root, which is identified by the presence of a package
		-- manager lock file.
		local package_manager_markers = {
			"package-lock.json",
			"yarn.lock",
			"pnpm-lock.yaml",
			"bun.lockb",
			"bun.lock",
		}
		local root_markers = {
			package_manager_markers,
			{ ".git" },
		}
		-- We fallback to the current working directory if no project root is found
		local project_root = vim.fs.root(bufnr, root_markers) or vim.fn.getcwd()

		on_dir(project_root)
	end,
}
