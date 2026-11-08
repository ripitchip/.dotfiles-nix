return {
	"amitds1997/remote-nvim.nvim",
	version = "*", -- pin to GitHub releases
	dependencies = {
		"nvim-lua/plenary.nvim",
		"MunifTanjim/nui.nvim",
		"nvim-telescope/telescope.nvim",
	},
	config = function()
		require("remote-nvim").setup({
			devpod = {
				binary = "devpod-cli",
				docker_binary = "docker",
			},
		})
	end,
}
