vim.g.mapleader = " "

local map = vim.keymap.set

map("n", "<leader>pv", vim.cmd.Ex)

map("v", "J", ":m '>+1<CR>gv=gv")
map("v", "K", ":m '<-2<CR>gv=gv")

map("n", "J", "mzJ`z")

map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")

map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")

map("x", "<leader>p", [["_dP]])
map({ "n", "v" }, "<leader>d", [["_d]])

map({ "n", "v" }, "<leader>y", [["+y]])
map("n", "<leader>Y", [["+Y]])

map({ "n", "v" }, "x", [["_x]])

map("v", "<leader><leader>f", [["hy:%s#<C-r>h##g<left><left><left>]])
map("n", "<leader><leader>f", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>]])

if vim.g.vscode then
	map("x", "gc", "<Plug>VSCodeCommentary")
	map("n", "gc", "<Plug>VSCodeCommentary")
	map("o", "gc", "<Plug>VSCodeCommentary")
	map("n", "gcc", "<Plug>VSCodeCommentaryLine")


	map("n", "gcc", "<Plug>VSCodeCommentaryLine")

	map("n", "<C-e>", function()
		print("hii")
		vim.fn["VSCodeCall"]("workbench.files.action.focusFilesExplorer")
	end)

	map("n", "<leader><C-w>", function()
		vim.fn["VSCodeCall"]("workbench.action.closeActiveEditor")
	end)
end
