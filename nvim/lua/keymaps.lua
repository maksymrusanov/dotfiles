-- ─────────────────────────────────────────────
-- Keymaps
-- ─────────────────────────────────────────────
local map = vim.keymap.set
-- ─────────────────────────────────────────────
-- Formatting
-- ─────────────────────────────────────────────
map("n", "=ap", "ma=ap'a", {
	desc = "Format paragraph",
})
map("n", "<leader>fm", function()
	vim.lsp.buf.format({ async = false })
end, {
	desc = "Format buffer",
})

map("n", "<leader>cw", function()
	vim.cmd([[silent! g/^\s*$/d _]])
end, {
	desc = "Remove empty lines",
})
map("n", "<leader>cf", function()
	local view = vim.fn.winsaveview()
	local ft = vim.bo.filetype
	if ft == "cpp" or ft == "c" or ft == "python" then
		vim.cmd([[silent! g/^\s*$/d _]])
	end
	if ft == "python" then
		vim.cmd("%!ruff format --stdin-filename % -")
	else
		vim.lsp.buf.format({ async = false })
	end
	vim.fn.winrestview(view)
end, {
	desc = "Clean and format code",
})
-- ─────────────────────────────────────────────
-- Save + format
-- ─────────────────────────────────────────────
map({ "n", "v", "i" }, "<C-s>", "<Esc><cmd>w<CR>", {
	desc = "Save file",
})
-- ─────────────────────────────────────────────
-- Search
-- ─────────────────────────────────────────────
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")
-- center cursor
map("n", "G", "Gzz")
map("n", "gg", "ggzz")
map("n", "<C-u>", "<C-u>zz", {
	desc = "Half page up",
})
map("n", "<C-d>", "<C-d>zz", {
	desc = "Half page down",
})
-- ─────────────────────────────────────────────
-- Window navigation
-- ─────────────────────────────────────────────
map("n", "<C-h>", "<C-w>h")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-l>", "<C-w>l")
-- ─────────────────────────────────────────────
-- Clipboard
-- ─────────────────────────────────────────────
map("n", "Y", '"+yy', {
	desc = "Copy line",
})
map("v", "Y", '"+y', {
	desc = "Copy selection",
})
-- ─────────────────────────────────────────────
-- Disable arrows
-- ─────────────────────────────────────────────
map("n", "<Up>", "<Nop>")
map("n", "<Down>", "<Nop>")
map("n", "<Left>", "<Nop>")
map("n", "<Right>", "<Nop>")
-- ─────────────────────────────────────────────
-- Disable Ex mode
-- ─────────────────────────────────────────────
map("n", "Q", "<Nop>")
-- ─────────────────────────────────────────────
-- Search replace word
-- ─────────────────────────────────────────────
map("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], {
	desc = "Replace word under cursor",
})
-- ─────────────────────────────────────────────
-- Select all
-- ─────────────────────────────────────────────
map("n", "<leader>a", "ggVG", {
	desc = "Select entire buffer",
})
-- ─────────────────────────────────────────────
-- Delete without yank
-- ─────────────────────────────────────────────
map({ "n", "v" }, "<leader>d", [["_d]], {
	desc = "Delete without yank",
})
-- ─────────────────────────────────────────────
-- LSP
-- ─────────────────────────────────────────────
-- gd, gr, K, <leader>rn, <leader>ca, [d, ]d are set per-buffer in lua/lsp.lua
map("n", "<leader>fs", vim.lsp.buf.document_symbol, {
	desc = "Find document symbols",
})

-- diagnostics
local function diag_jump(count)
	vim.diagnostic.jump({
		count = count,
		on_jump = function(_, buf)
			vim.diagnostic.open_float({ bufnr = buf, scope = "cursor", focus = false })
		end,
	})
end

vim.keymap.set("n", "[d", function() diag_jump(-1) end, { desc = "Previous diagnostic" })
vim.keymap.set("n", "]d", function() diag_jump(1) end, { desc = "Next diagnostic" })
-- ─────────────────────────────────────────────
-- Plugins
-- ─────────────────────────────────────────────
map("n", "<C-t>", function()
	require("neo-tree.command").execute({ toggle = true, dir = vim.fn.getcwd() })
end, {
	desc = "Toggle Neo-tree (cwd)",
})
map("n", "<leader><leader>", function()
	require("fff").find_files()
end, {
	desc = "Find files",
})
map("n", "<C-p>", function()
	require("fff").live_grep()
end, {
	desc = "Live grep",
})
map("n", "<C-q>", "<cmd>ToggleTerm<CR>", {
	desc = "Terminal",
})
map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", {
	desc = "Diagnostics",
})
map("n", "<leader>ut", "<cmd>UndotreeToggle<CR>", {
	desc = "Undo tree",
})
-- ─────────────────────────────────────────────
-- Terminal mode
-- ─────────────────────────────────────────────
map("t", "<Esc>", [[<C-\><C-n>]], {
	desc = "Exit terminal mode",
})
-- ─────────────────────────────────────────────
-- Finder keymaps (fff + fzf-lua)
-- ─────────────────────────────────────────────
vim.keymap.set("n", "<leader>ff", function()
	require("fff").find_files_in_dir(vim.fn.expand("~"))
end, { desc = "Find files in home" })

vim.keymap.set("n", "<leader>fb", "<cmd>FzfLua buffers<CR>", {
	desc = "Find buffers",
})
vim.keymap.set("n", "<leader>fh", "<cmd>FzfLua helptags<CR>", {
	desc = "Find help",
})

-- File tabs (bufferline)
map("n", "<S-l>", "<cmd>BufferLineCycleNext<CR>", { desc = "Next file" })
map("n", "<S-h>", "<cmd>BufferLineCyclePrev<CR>", { desc = "Previous file" })
map("n", "<leader>q", function()
	require("snacks").bufdelete()
end, { desc = "Close active tab" })
map("n", "<leader>bd", function()
	require("snacks").bufdelete()
end, { desc = "Close file" })
