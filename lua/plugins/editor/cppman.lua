return {
	"simonwinther/cppman.nvim",
	version = "*",
	cmd = "CPPMan",
	dependencies = { "ibhagwan/fzf-lua" },
	config = function()
		require("cppman").setup({
			picker = { provider = "fzf-lua" },
		})

		-- Buffer-local maps in C/C++ files only.
		vim.api.nvim_create_autocmd("FileType", {
			pattern = { "cpp", "c" },
			callback = function(args)
				vim.keymap.set("n", "<leader>cu", function()
					require("cppman").open_for(vim.fn.expand("<cword>"))
				end, { buffer = args.buf, desc = "[C++] open cppman under cursor" })
			end,
		})
	end,
}
