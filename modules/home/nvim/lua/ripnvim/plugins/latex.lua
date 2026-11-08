return {
	"lervag/vimtex",
	config = function()
		local g = vim.g

		g.vimtex_view_method = "zathura"

		g.vimtex_compiler_latexmk_engines = { ["_"] = "-xelatex" }

		g.vimtex_compiler_latexmk = {
			aux_dir = ".build",
			options = {
				"--shell-escape",
				"-verbose",
				"-file-line-error",
				"-synctex=1",
				"-interaction=nonstopmode",
			},
		}
	end,
}
