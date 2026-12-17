-- Run with :checkhealth bootstrap
local M = {}

function M.check()
	local bootstrap = require("bootstrap")
	local health = vim.health

	health.start("Neovim")
	if vim.fn.has("nvim-0.11") == 1 then
		health.ok("Neovim " .. tostring(vim.version()))
	else
		health.error("Neovim 0.11 or newer is required (vim.lsp.config)")
	end

	health.start("Installed automatically by Mason (:BootstrapTools)")
	for _, t in ipairs(bootstrap.tools) do
		if vim.fn.executable(t.exe) == 1 then
			health.ok(t.exe)
		elseif t.needs and vim.fn.executable(t.needs) == 0 then
			health.warn(t.exe .. " is missing, and its installer needs " .. t.needs)
		else
			health.warn(t.exe .. " is missing, run :BootstrapTools")
		end
	end

	health.start("Install with your system package manager")
	for _, t in ipairs(bootstrap.manual) do
		local found = vim.fn.executable(t.exe) == 1
		for _, alt in ipairs(t.alt or {}) do
			found = found or vim.fn.executable(alt) == 1
		end
		if found then
			health.ok(t.exe)
		else
			health.warn(t.exe .. " not found: " .. t.why)
		end
	end
end

return M
