return {
	"tpope/vim-repeat",

	{
		"nvim-treesitter/nvim-treesitter",
		branch = "master",
		build = ":TSUpdate",
	},
	{
		"RRethy/nvim-treesitter-textsubjects",
		dependencies = { "nvim-treesitter" },
	},
	{
		"nvim-treesitter/nvim-treesitter-textobjects",
		branch = "master",
		dependencies = { "nvim-treesitter" },
	},
	{
		"nat-418/boole.nvim",
		config = function()
			require("boole").setup({
				mappings = {
					increment = "<C-a>",
					decrement = "<C-x>",
				},
			})
		end,
	},

	{
		"nvim-tree/nvim-tree.lua",
		cond = not isVscode,
		init = function()
			vim.g.loaded_netrw = 1
			vim.g.loaded_netrwPlugin = 1
		end,
		config = function()
			vim.opt.termguicolors = true

			vim.keymap.set("n", "<c-e>", ":NvimTreeFindFileToggle<CR>")

			require("nvim-tree").setup({
				view = {
					adaptive_size = true,
				},
			})

			vim.cmd("autocmd Colorscheme * highlight NvimTreeNormal guibg=#00000000 guifg=#9da5b3")
		end,
	},
	{
		"nvim-lualine/lualine.nvim",
		cond = not isVscode,
		dependencies = {
			"nvim-tree/nvim-web-devicons",
		},
	},
	{ "nvim-tree/nvim-web-devicons", cond = not isVscode },
	{ "tpope/vim-commentary", cond = not isVscode },
	{ "luckasRanarison/tree-sitter-hypr", cond = not isVscode },
	{ "NvChad/nvim-colorizer.lua", config = true, cond = not isVscode },
	{ "ellisonleao/gruvbox.nvim", priority = 1000 ,cond = not isVscode, 
	   config = function()
		require("gruvbox").setup({
			  terminal_colors = true,
			  undercurl = true,
			  underline = true,
			  bold = true,
			  italic = {
				strings = true,
				emphasis = true,
				comments = true,
				operators = false,
				folds = true,
			  },
			  strikethrough = true,
			  invert_selection = true,
			  invert_signs = true,
			  invert_tabline = true,
			  invert_intend_guides = false,
			  inverse = true,
			  contrast = "hard",
			  dim_inactive = false,
			  transparent_mode = true,
			})
	vim.o.background = "dark"
	vim.cmd("colorscheme gruvbox")
	end},
	
}
