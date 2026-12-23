return {
	{
		"kristijanhusak/vim-dadbod-ui",
		dependencies = {
			{ "tpope/vim-dadbod", lazy = true },
			{ "kristijanhusak/vim-dadbod-completion", lazy = true },
		},
		init = function()
			vim.g.db_ui_winwidth = 60
			vim.g.db_ui_win_position = "left"
			vim.o.previewheight = 25
		end,
	},
}
