-- ─────────────────────────────────────────────
-- LSP setup (Neovim 0.11+)
-- ─────────────────────────────────────────────
local capabilities = require("blink.cmp").get_lsp_capabilities()
-- ─────────────────────────────────────────────
-- Keymaps
-- ─────────────────────────────────────────────
local on_attach = function(_, bufnr)
	-- Signature Help
	vim.keymap.set("i", "<C-k>", vim.lsp.buf.signature_help, {
		buffer = bufnr,
		desc = "Signature help",
		silent = true,
	})
	local map = function(keys, func, desc)
		vim.keymap.set("n", keys, func, {
			buffer = bufnr,
			desc = desc,
			silent = true,
		})
	end
	-- Navigation
	map("gd", vim.lsp.buf.definition, "Go to definition")
	map("gr", vim.lsp.buf.references, "References")
	map("K", vim.lsp.buf.hover, "Hover")
	-- Actions
	map("<leader>rn", vim.lsp.buf.rename, "Rename")
	map("<leader>ca", vim.lsp.buf.code_action, "Code action")
end
-- ─────────────────────────────────────────────
-- LSP Servers
-- ─────────────────────────────────────────────
local servers = {
	-- Python
	pyright = {
		settings = {
			python = {
				analysis = {
					autoSearchPaths = true,
					diagnosticMode = "openFilesOnly",
					useLibraryCodeForTypes = true,
				},
			},
		},
	},
	ruff = {},
	-- Lua
	lua_ls = {
		settings = {
			Lua = {
				diagnostics = {
					globals = { "vim" },
				},
				workspace = {
					checkThirdParty = false,
				},
			},
		},
	},
	-- C / C++ / ROS 2 / PlatformIO / ESP32
	clangd = {
		cmd = {
			"clangd",
			"--background-index",
			"--clang-tidy",
			"--completion-style=detailed",
			"--header-insertion=iwyu",
			"--query-driver=/usr/bin/g++,/usr/bin/gcc,/home/max/.platformio/packages/**/bin/*g++,/home/max/.platformio/packages/**/bin/*gcc",
		},
		filetypes = {
			"c",
			"cpp",
			"objc",
			"objcpp",
			"cuda",
		},
		root_markers = {
			"compile_commands.json",
			"platformio.ini",
			"compile_flags.txt",
			".clangd",
			"CMakeLists.txt",
			".git",
		},
	},
	-- Rust
	rust_analyzer = {
		cmd = {
			"rust-analyzer",
		},
		filetypes = {
			"rust",
		},
		root_markers = {
			"Cargo.toml",
			"rust-project.json",
		},
	},
	-- Web
	cssls = {},
	html = {},
	emmet_ls = {
		filetypes = { "html", "css", "scss", "javascriptreact", "typescriptreact", "xml" },
	},
	-- Docker
	dockerls = {},
	docker_compose_language_service = {},
	-- XML (ROS 2 launch files, package.xml, URDF/xacro)
	lemminx = {
		settings = {
			xml = {
				format = {
					enabled = true,
					splitAttributes = "preserve",
					maxLineWidth = 120,
				},
				validation = {
					noGrammar = "hint",
				},
				fileAssociations = {
					{
						pattern = "**/*.urdf",
						systemId = "https://raw.githubusercontent.com/ros/urdfdom/master/xsd/urdf.xsd",
					},
				},
			},
		},
	},
}

vim.filetype.add({
	extension = {
		launch = "xml",
		urdf = "xml",
		xacro = "xml",
		sdf = "xml",
	},
})
-- ─────────────────────────────────────────────
-- Configure LSP
-- ─────────────────────────────────────────────
for server, config in pairs(servers) do
	vim.lsp.config(
		server,
		vim.tbl_deep_extend("force", config, {
			capabilities = capabilities,
			on_attach = on_attach,
		})
	)
	vim.lsp.enable(server)
end
