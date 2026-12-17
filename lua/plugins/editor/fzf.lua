return {
	-- Fallback fzf binary for machines that don't have one on PATH.
	-- Never loaded as a plugin; lazy.nvim only clones it and runs the build.
	{ "junegunn/fzf", lazy = true, build = "./install --bin" },
	{
	"ibhagwan/fzf-lua",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	config = function()
		local fzf = require("fzf-lua")
		local has_rg = vim.fn.executable("rg") == 1

		local fzf_bin
		if vim.fn.executable("fzf") == 0 then
			local bundled = vim.fn.stdpath("data") .. "/lazy/fzf/bin/fzf"
			if vim.fn.executable(bundled) == 1 then
				fzf_bin = bundled
			end
		end

		fzf.setup({
			fzf_bin = fzf_bin,
			winopts = function()
				local width = vim.o.columns
				local height = vim.o.lines

				if width >= 150 then
					-- Horizontal (side by side preview)
					return {
						width = 0.9,
						height = 0.9,
						preview = { layout = "horizontal", ratio = 50 },
					}
				else
					-- Vertical (preview on bottom)
					return {
						width = 0.9,
						height = 0.9,
						preview = { layout = "vertical", ratio = 50 },
					}
				end
			end,
			-- Only use the custom rg setup where rg exists; otherwise fzf-lua falls back to fd/find/grep.
			files = has_rg and {
				-- Keep VCS metadata and language-server indexes out everywhere.
				-- Project-specific build artifacts belong in a repo-local .ignore.
				-- rg enumerates this repository roughly 10x faster than fd.
				cmd = "rg --files --color=never "
					.. "--glob '!.git/**' --glob '!.hg/**' --glob '!.cache/**'",
				hidden = false,
				no_ignore = false,
			} or nil,
			grep = has_rg and {
				rg_opts = "--column --line-number --no-heading --color=always --smart-case "
					.. "--max-columns=4096 --glob '!.git/**' --glob '!.hg/**' --glob '!.cache/**' -e",
			} or nil,
		})

		local function scoped_picker_opts()
			local repo = vim.fs.root(vim.fn.getcwd(), { ".hg", ".git" }) or vim.fn.getcwd()
			local zacapa = repo .. "/vobs/dsl/sw/y/src/zacapa"

			-- Only apply the Zacapa scope when this picker is opened in that repository.
			if not (vim.uv or vim.loop).fs_stat(zacapa) then
				return {}
			end

			local function toggle_scope(_, opts)
				local current = vim.fs.normalize(opts.cwd or vim.fn.getcwd())
				local next_cwd = current == vim.fs.normalize(zacapa) and repo or zacapa
				local new_opts = vim.tbl_deep_extend("force", {}, opts.__call_opts or {}, {
					cwd = next_cwd,
					resume = true,
				})

				opts.__call_fn(new_opts)
			end

			return {
				cwd = zacapa,
				cwd_header = true,
				actions = {
					["alt-a"] = {
						fn = toggle_scope,
						reuse = true,
						header = false,
					},
				},
			}
		end

		local function browse_files()
			fzf.files(scoped_picker_opts())
		end

		vim.keymap.set("n", "<leader>bf", browse_files, { desc = "Browse Files (alt-a toggles repo scope)" })
		vim.keymap.set("n", "<leader>bF", fzf.files, { desc = "Browse Files (unscoped)" })
		vim.keymap.set("n", "<leader>bt", function()
			fzf.live_grep(scoped_picker_opts())
		end, { desc = "Browse Text (alt-a toggles repo scope)" })
		vim.keymap.set("n", "<leader>bT", fzf.live_grep, { desc = "Browse Text (unscoped)" })
		vim.keymap.set("n", "<leader>bw", function()
			fzf.grep_cword(scoped_picker_opts())
		end, { desc = "Browse Word (alt-a toggles repo scope)" })
		vim.keymap.set("n", "<leader>br", fzf.oldfiles, { desc = "Browse Recent files" })
		vim.keymap.set("n", "<leader>bb", fzf.buffers, { desc = "Browse Buffers" })
		vim.keymap.set("n", "<leader>p", fzf.commands, { desc = "Command palette" })
		vim.keymap.set("n", "<leader>bk", fzf.keymaps, { desc = "Browse Keymaps" })
		vim.keymap.set("n", "<leader>bc", function()
			fzf.colorschemes({
				actions = {
					["default"] = function(selected)
						local scheme = selected[1]
						vim.cmd.colorscheme(scheme)
						local f = io.open(vim.fn.stdpath("config") .. "/.colorscheme", "w")
						if f then
							f:write(scheme)
							f:close()
						end
					end,
				},
			})
		end, { desc = "Browse Colorschemes" })
	end,
	},
}
