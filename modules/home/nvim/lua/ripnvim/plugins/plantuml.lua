return {
	{ "weirongxu/plantuml-previewer.vim" },
	{ "aklt/plantuml-syntax" },
	{ "tyru/open-browser.vim" },
	{
		"skanehira/preview-uml.vim",
		config = function()
			vim.g.preview_uml_url = "http://localhost:8888"
		end,
	},
}
