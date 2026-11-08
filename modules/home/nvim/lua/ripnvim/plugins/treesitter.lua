return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		build = ":TSUpdate",
		config = function()
			require("nvim-treesitter").install({
				"vimdoc",
				"javascript",
				"typescript",
				"c",
				"lua",
				"rust",
				"nix",
			})
		end,
	},
	"nvim-treesitter/nvim-treesitter-context",
}
