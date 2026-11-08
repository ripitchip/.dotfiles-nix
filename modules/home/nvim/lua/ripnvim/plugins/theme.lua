return {
	"nyoom-engineering/oxocarbon.nvim",
	{ "catppuccin/nvim", name = "catppuccin" },
	{
		"folke/tokyonight.nvim",
		priority = 1000,
		config = function()
			vim.cmd.colorscheme("tokyonight-night")
		end,
	},
}
