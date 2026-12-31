return {
	{
		"rachartier/tiny-code-action.nvim",
		event = "LspAttach",
		dependencies = {
			"nvim-lua/plenary.nvim",
			"nvim-telescope/telescope.nvim",
		},
		opts = {},
		keys = {
			{
				"<leader>ca",
				function()
					require("tiny-code-action").code_action()
				end,
				mode = { "n", "x" },
				desc = "Code action",
			},
		},
	},

	{
		"stevearc/quicker.nvim",
		ft = "qf",
		opts = {},
	},

	{
		"Wansmer/treesj",
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		opts = { use_default_keymaps = false },
		keys = {
			{ "<leader>m", "<cmd>TSJToggle<cr>", desc = "Toggle split/join" },
		},
	},

	{
		"rachartier/tiny-cmdline.nvim",
		init = function()
			vim.o.cmdheight = 0
			require("vim._core.ui2").enable({})
		end,
	},
	{
		"rachartier/tiny-inline-diagnostic.nvim",
		event = "VeryLazy",
		priority = 1000,
		config = function()
			require("tiny-inline-diagnostic").setup()
			vim.diagnostic.config({ virtual_text = false })
		end,
	},

	{
		"refractalize/oil-git-status.nvim",
		dependencies = { "stevearc/oil.nvim" },
		config = true,
	},

	{
		"kevinhwang91/nvim-hlslens",
		event = "CmdlineEnter",
		opts = {},
	},

	{
		"m4xshen/smartcolumn.nvim",
		event = "BufReadPost",
		opts = {
			colorcolumn = "100",
		},
	},

	{
		"mawkler/modicator.nvim",
		event = "ModeChanged",
		init = function()
			vim.opt.cursorline = true
			vim.opt.number = true
			vim.opt.termguicolors = true
		end,
		opts = {},
	},

	{
		"abecodes/tabout.nvim",
		event = "InsertCharPre",
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		opts = {},
	},
}
