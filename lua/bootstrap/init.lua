-- Installs external tools (language servers, formatters, ...) that are missing
-- on a new machine, through Mason. Nothing runs when everything is already on
-- PATH: the only startup cost is one `executable()` check per tool.
local M = {}

-- exe:   binary that must be on PATH (Mason's bin dir counts, mason.setup() adds it)
-- pkg:   Mason package that provides it
-- needs: runtime the Mason package requires; the tool is skipped if it's absent
M.tools = {
	{ exe = "clangd", pkg = "clangd" },
	{ exe = "lua-language-server", pkg = "lua-language-server" },
	{ exe = "basedpyright-langserver", pkg = "basedpyright", needs = "python3" },
	{ exe = "stylua", pkg = "stylua" },
	{ exe = "black", pkg = "black", needs = "python3" },
	{ exe = "clang-format", pkg = "clang-format", needs = "python3" },
	{ exe = "tree-sitter", pkg = "tree-sitter-cli" },
	{ exe = "rust-analyzer", pkg = "rust-analyzer", needs = "cargo" },
}

-- Tools that Mason can't provide. Only used by :checkhealth bootstrap.
M.manual = {
	{ exe = "git", why = "plugin manager" },
	{ exe = "cc", alt = { "gcc", "clang" }, why = "compiling treesitter parsers" },
	{ exe = "curl", alt = { "wget" }, why = "downloading fzf, Mason packages" },
	{ exe = "unzip", why = "Mason packages" },
	{ exe = "rg", why = "faster file search in fzf-lua (optional)" },
	{ exe = "lazygit", why = "<leader>lg (optional)" },
	{ exe = "hg", why = "Mercurial plugins (optional)" },
	{ exe = "cppman", why = ":CPPMan (optional)" },
}

local function has(exe)
	return vim.fn.executable(exe) == 1
end

function M.missing()
	return vim.tbl_filter(function(t)
		return not has(t.exe) and (not t.needs or has(t.needs))
	end, M.tools)
end

local function done()
	vim.api.nvim_exec_autocmds("User", { pattern = "BootstrapToolsReady", modeline = false })
end

function M.install_missing()
	local missing = M.missing()
	if #missing == 0 then
		done()
		return
	end

	local registry = require("mason-registry")
	registry.refresh(vim.schedule_wrap(function()
		local pending = #missing
		local installed, failed = {}, {}

		local function finish_one()
			pending = pending - 1
			if pending > 0 then
				return
			end
			if #installed > 0 then
				vim.notify("Installed: " .. table.concat(installed, ", ") .. "\nReopen the file to start its server.")
			end
			if #failed > 0 then
				vim.notify("Could not install: " .. table.concat(failed, ", ") .. "\nSee :Mason", vim.log.levels.WARN)
			end
			done()
		end

		for _, tool in ipairs(missing) do
			local ok, pkg = pcall(registry.get_package, tool.pkg)
			if not ok or pkg:is_installing() then
				table.insert(failed, tool.pkg)
				finish_one()
			elseif pkg:is_installed() then
				-- Installed but not on PATH (odd setup); nothing more we can do here.
				finish_one()
			else
				vim.notify("Installing " .. tool.pkg .. "...")
				pkg:install(
					{},
					vim.schedule_wrap(function(success)
						table.insert(success and installed or failed, tool.pkg)
						finish_one()
					end)
				)
			end
		end
	end))
end

function M.setup()
	vim.api.nvim_create_user_command("BootstrapTools", M.install_missing, {
		desc = "Install missing language servers and formatters with Mason",
	})
	-- After the UI is up, so a first run never delays startup.
	vim.api.nvim_create_autocmd("User", {
		pattern = "VeryLazy",
		once = true,
		callback = vim.schedule_wrap(M.install_missing),
	})
end

return M
