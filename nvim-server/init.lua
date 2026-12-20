-- Лёгкий конфиг для серверов: один файл, без плагинов и сети. Neovim 0.7+
if vim.loader then vim.loader.enable() end

vim.g.mapleader = " "
vim.g.maplocalleader = " "

for _, p in ipairs({ "node", "perl", "python3", "ruby" }) do
	vim.g["loaded_" .. p .. "_provider"] = 0
end

-- ─────────────────────────────────────────────
-- Options
-- ─────────────────────────────────────────────
local opt = vim.opt

opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "auto"
opt.wrap = false
opt.scrolloff = 8
opt.mouse = "" -- выделение мышью остаётся за терминалом
opt.list = true -- показывать табы и хвостовые пробелы (важно для YAML)
opt.listchars = { tab = "> ", trail = "·", nbsp = "+" }

opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.smartindent = true

opt.ignorecase = true
opt.smartcase = true
opt.splitright = true
opt.splitbelow = true
opt.wildmode = "longest:full,full"
opt.wildignorecase = true
opt.modeline = false -- не исполнять настройки из чужих файлов

local undo_dir = vim.fn.expand("~/.undodir")
if vim.fn.isdirectory(undo_dir) == 0 then
	vim.fn.mkdir(undo_dir, "p", "0700")
end
opt.undodir = undo_dir
opt.undofile = true

pcall(vim.cmd, "colorscheme habamax")

-- user@host в статусной строке, чтобы не перепутать сервер
local user = vim.env.USER or vim.env.LOGNAME or "?"
local who = (user .. "@" .. vim.fn.hostname()):gsub("%%", "%%%%")
opt.laststatus = 2
opt.statusline = " " .. who .. " │ %<%F %m%r%h%=%y %{&fenc} %{&ff} │ %l:%c %p%% "

-- ─────────────────────────────────────────────
-- Clipboard: копирование на локальную машину через SSH (OSC 52)
-- ─────────────────────────────────────────────
if not vim.env.DISPLAY and not vim.env.WAYLAND_DISPLAY then
	local last = { {}, "v" }
	local function copy(lines, regtype)
		last = { lines, regtype }
		local b64 = vim.fn.system("base64 | tr -d '\\n'", table.concat(lines, "\n"))
		if vim.v.shell_error == 0 then
			vim.api.nvim_chan_send(vim.v.stderr, "\27]52;c;" .. b64 .. "\7")
		end
	end
	-- Буфер терминала не читаем: многие терминалы это запрещают, и nvim зависает.
	-- Вставка с локальной машины - Ctrl+Shift+V.
	local function paste() return last end
	vim.g.clipboard = {
		name = "osc52",
		copy = { ["+"] = copy, ["*"] = copy },
		paste = { ["+"] = paste, ["*"] = paste },
	}
end

-- ─────────────────────────────────────────────
-- Поиск: результаты в quickfix (rg, если есть, иначе find/grep)
-- ─────────────────────────────────────────────
local has_rg = vim.fn.executable("rg") == 1

local function show(lines, title, efm)
	if #lines == 0 then
		vim.notify("Ничего не найдено")
		return
	end
	vim.fn.setqflist({}, " ", { title = title, lines = lines, efm = efm })
	if #lines == 1 then
		vim.cmd("cfirst")
	else
		vim.cmd("botright copen")
	end
end

local function ask(prompt, fn)
	vim.ui.input({ prompt = prompt }, function(text)
		if text and text ~= "" then fn(text) end
	end)
end

local function find_files()
	ask("Файл: ", function(name)
		show(vim.fn.systemlist({
			"sh", "-c",
			[[find . -xdev \( -name .git -o -name node_modules \) -prune -o -type f -ipath "*$1*" -print 2>/dev/null | head -n 1000]],
			"sh", name,
		}), "Файлы: " .. name, "%f")
	end)
end

local function grep()
	ask("Grep: ", function(text)
		local tool = has_rg and [[rg --vimgrep --smart-case --hidden -g '!.git' -e "$1" .]]
			or [[grep -rnIH --exclude-dir=.git -e "$1" .]]
		show(vim.fn.systemlist({
			"sh", "-c", tool .. " 2>/dev/null | head -n 1000", "sh", text,
		}), "Grep: " .. text, has_rg and "%f:%l:%c:%m" or "%f:%l:%m")
	end)
end

-- ─────────────────────────────────────────────
-- Терминал снизу
-- ─────────────────────────────────────────────
local term_buf
local function toggle_term()
	if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
		local win = vim.fn.bufwinid(term_buf)
		if win ~= -1 then
			if #vim.api.nvim_tabpage_list_wins(0) > 1 then vim.api.nvim_win_close(win, true) end
			return
		end
		vim.cmd("botright 15split")
		vim.api.nvim_win_set_buf(0, term_buf)
	else
		vim.cmd("botright 15split | terminal")
		term_buf = vim.api.nvim_get_current_buf()
		vim.bo[term_buf].buflisted = false
	end
	vim.cmd("startinsert")
end

-- ─────────────────────────────────────────────
-- Keymaps (как в основном конфиге)
-- ─────────────────────────────────────────────
local function map(mode, lhs, rhs, desc)
	vim.keymap.set(mode, lhs, rhs, { desc = desc })
end

map({ "n", "v", "i" }, "<C-s>", "<Esc><cmd>w<CR>", "Save file")

map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")
map("n", "G", "Gzz")
map("n", "gg", "ggzz")
map("n", "<C-u>", "<C-u>zz", "Half page up")
map("n", "<C-d>", "<C-d>zz", "Half page down")
map("n", "<Esc>", "<cmd>nohlsearch<CR>")

map("n", "<C-h>", "<C-w>h")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-l>", "<C-w>l")

map("n", "Y", '"+yy', "Copy line")
map("v", "Y", '"+y', "Copy selection")
map({ "n", "v" }, "<leader>d", [["_d]], "Delete without yank")
map("n", "<leader>a", "ggVG", "Select entire buffer")
map("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], "Replace word under cursor")

for _, key in ipairs({ "<Up>", "<Down>", "<Left>", "<Right>", "Q" }) do
	map("n", key, "<Nop>")
end

map("n", "<leader><leader>", find_files, "Find files")
map("n", "<C-p>", grep, "Grep")
map("n", "<leader>fb", ":ls<CR>:b ", "Buffers")
map("n", "]q", "<cmd>cnext<CR>", "Next result")
map("n", "[q", "<cmd>cprev<CR>", "Previous result")

map("n", "<C-t>", "<cmd>Lexplore!<CR>", "File tree (справа, как neo-tree)")
map({ "n", "t" }, "<C-q>", toggle_term, "Terminal")
map("t", "<Esc>", [[<C-\><C-n>]], "Exit terminal mode")

map("n", "<leader>fh", ":help ", "Find help")
map("n", "<leader>ff", "<cmd>Explore ~<CR>", "Browse home")

-- ─────────────────────────────────────────────
-- Formatting
-- ─────────────────────────────────────────────
local function lsp_format()
	if vim.lsp.buf.format then
		vim.lsp.buf.format({ async = false })
	else
		vim.lsp.buf.formatting_sync() -- nvim 0.7
	end
end

local function has_lsp()
	local clients = vim.lsp.get_clients and vim.lsp.get_clients({ bufnr = 0 }) or vim.lsp.buf_get_clients(0)
	return next(clients) ~= nil
end

map("n", "=ap", "ma=ap'a", "Format paragraph")
map("n", "<leader>fm", lsp_format, "Format buffer")
map("n", "<leader>cw", [[<cmd>silent! g/^\s*$/d _<CR>]], "Remove empty lines")
map("n", "<leader>ct", function()
	local view = vim.fn.winsaveview()
	vim.cmd([[silent! keeppatterns %s/\s\+$//e]])
	vim.fn.winrestview(view)
end, "Trim trailing whitespace")
map("n", "<leader>cf", function()
	local view = vim.fn.winsaveview()
	local ft = vim.bo.filetype
	if ft == "cpp" or ft == "c" or ft == "python" then
		vim.cmd([[silent! g/^\s*$/d _]])
	end
	if ft == "python" and vim.fn.executable("ruff") == 1 then
		vim.cmd("%!ruff format --stdin-filename % -")
	elseif has_lsp() then
		lsp_format()
	else
		vim.cmd("normal! gg=G") -- встроенные отступы, если нет LSP
	end
	vim.fn.winrestview(view)
end, "Clean and format code")

-- ─────────────────────────────────────────────
-- Diagnostics / LSP (если на сервере есть LSP)
-- ─────────────────────────────────────────────
local function diag_jump(count)
	if vim.diagnostic.jump then
		vim.diagnostic.jump({ count = count, float = true })
	elseif count > 0 then
		vim.diagnostic.goto_next()
	else
		vim.diagnostic.goto_prev()
	end
end
map("n", "[d", function() diag_jump(-1) end, "Previous diagnostic")
map("n", "]d", function() diag_jump(1) end, "Next diagnostic")

-- вместо Trouble: диагностика в location list
map("n", "<leader>xx", function()
	if vim.fn.getloclist(0, { winid = 0 }).winid ~= 0 then
		vim.cmd("lclose")
	else
		vim.diagnostic.setloclist()
	end
end, "Diagnostics")

map("n", "<leader>fs", function() vim.lsp.buf.document_symbol() end, "Find document symbols")

if vim.fn.has("nvim-0.8") == 1 then
	vim.api.nvim_create_autocmd("LspAttach", {
		callback = function(ev)
			local function bmap(mode, lhs, rhs, desc)
				vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, desc = desc, silent = true })
			end
			bmap("i", "<C-k>", vim.lsp.buf.signature_help, "Signature help")
			bmap("n", "gd", vim.lsp.buf.definition, "Go to definition")
			bmap("n", "gr", vim.lsp.buf.references, "References")
			bmap("n", "K", vim.lsp.buf.hover, "Hover")
			bmap("n", "<leader>rn", vim.lsp.buf.rename, "Rename")
			bmap("n", "<leader>ca", vim.lsp.buf.code_action, "Code action")
		end,
	})
end

-- вместо undotree: встроенный :Undotree (nvim 0.12+), иначе :undolist
map("n", "<leader>ut", function()
	pcall(vim.cmd, "packadd nvim.undotree")
	if vim.fn.exists(":Undotree") == 2 then
		vim.cmd("Undotree")
	else
		vim.cmd("undolist")
	end
end, "Undo tree")

-- netrw
vim.g.netrw_banner = 0
vim.g.netrw_liststyle = 3
vim.g.netrw_winsize = 25
vim.g.netrw_altv = 0 -- дерево справа (Lexplore!): файлы открываются слева

-- ─────────────────────────────────────────────
-- Autocommands
-- ─────────────────────────────────────────────
local group = vim.api.nvim_create_augroup("server", { clear = true })
local function au(event, pattern, callback)
	vim.api.nvim_create_autocmd(event, { group = group, pattern = pattern, callback = callback })
end

-- Вернуться на последнюю позицию в файле
au("BufReadPost", "*", function()
	local line = vim.fn.line([['"]])
	if line > 1 and line <= vim.fn.line("$") and vim.bo.filetype ~= "gitcommit" then
		vim.cmd([[normal! g`"]])
	end
end)

-- Большие логи (>10 МБ): без swap, undo и подсветки
au("BufReadPre", "*", function(ev)
	if vim.fn.getfsize(ev.match) > 10 * 1024 * 1024 then
		vim.b[ev.buf].bigfile = true
		vim.bo[ev.buf].swapfile = false
		vim.bo[ev.buf].undofile = false
	end
end)
au("FileType", "*", function(ev)
	if vim.b[ev.buf].bigfile then
		vim.schedule(function()
			if vim.api.nvim_buf_is_valid(ev.buf) then vim.bo[ev.buf].syntax = "" end
		end)
	end
end)

-- Не оставлять undo-историю временных файлов (sudoedit, секреты)
au({ "BufReadPre", "BufNewFile" }, { "/tmp/*", "/var/tmp/*", "/dev/shm/*" }, function(ev)
	vim.bo[ev.buf].undofile = false
end)

au("FileType", { "yaml", "json", "html", "css", "javascript", "typescript" }, function()
	vim.opt_local.tabstop = 2
	vim.opt_local.shiftwidth = 2
end)
