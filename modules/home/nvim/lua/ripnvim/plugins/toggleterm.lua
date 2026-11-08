return {
	"akinsho/toggleterm.nvim",
	version = "*",
	opts = {},
	config = function(_, opts)
		require("toggleterm").setup(opts)

		local function set_terminal_keymaps()
			local topts = { buffer = 0 }
			vim.keymap.set("t", "<esc>", [[<C-\><C-n>]], topts)
			vim.keymap.set("t", "jk", [[<C-\><C-n>]], topts)
			vim.keymap.set("t", "<C-h>", [[<Cmd>wincmd h<CR>]], topts)
			vim.keymap.set("t", "<C-j>", [[<Cmd>wincmd j<CR>]], topts)
			vim.keymap.set("t", "<C-k>", [[<Cmd>wincmd k<CR>]], topts)
			vim.keymap.set("t", "<C-l>", [[<Cmd>wincmd l<CR>]], topts)
			vim.keymap.set("t", "<C-w>", [[<C-\><C-n><C-w>]], topts)
		end

		vim.api.nvim_create_autocmd("TermOpen", {
			pattern = "term://*toggleterm#*",
			callback = set_terminal_keymaps,
		})

		local Terminal = require("toggleterm.terminal").Terminal
		local k9s = Terminal:new({
			cmd = "k9s",
			display_name = "k9s",
			direction = "float",
			close_on_exit = true,
		})

		vim.api.nvim_create_user_command("K9s", function()
			k9s:toggle()
		end, {})
	end,
}
