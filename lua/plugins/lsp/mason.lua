return {
	"williamboman/mason-lspconfig.nvim",
	dependencies = {
		"williamboman/mason.nvim",
		"neovim/nvim-lspconfig",
	},
	config = function()
		require("mason").setup()
		-- Installs missing servers/formatters after startup (see lua/bootstrap/init.lua)
		require("bootstrap").setup()
	end,
}
