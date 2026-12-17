-- ============================================================================
-- BASIC SETTINGS
-- ============================================================================
vim.g.mapleader = " " -- Set leader key first, before any mappings

-- This config uses vim.lsp.config and the treesitter main branch (Neovim 0.11+).
if vim.fn.has("nvim-0.11") == 0 then
	vim.api.nvim_echo({ { "This config needs Neovim 0.11 or newer.", "ErrorMsg" } }, true, {})
	return
end

-- Indentation
vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.autoindent = true

-- UI
vim.opt.number = true
vim.opt.cursorline = true
vim.opt.updatetime = 250 -- Faster CursorHold (LSP reference highlighting)

-- System
-- Remote (SSH) sessions: copy via OSC 52 so the text reaches the local terminal.
-- Local sessions: leave clipboard unset so nvim uses the OS provider (xclip, wl-copy, ...).
if vim.env.NVIM_REMOTE == "1" then
	vim.g.clipboard = {
		name = "OSC 52",
		copy = {
			["+"] = require("vim.ui.clipboard.osc52").copy("+"),
			["*"] = require("vim.ui.clipboard.osc52").copy("*"),
		},
		paste = {
			["+"] = require("vim.ui.clipboard.osc52").paste("+"),
			["*"] = require("vim.ui.clipboard.osc52").paste("*"),
		},
	}
end
-- Yanks go to the system clipboard too; p/P stay on nvim's own registers.
vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Copy yanked text to the system clipboard",
	callback = function()
		local event = vim.v.event
		if event.operator == "y" and event.regname == "" then
			vim.fn.setreg("+", event.regcontents, event.regtype)
		end
	end,
})
-- ============================================================================
-- PLUGIN MANAGER (LAZY.NVIM)
-- ============================================================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local lazyrepo = "https://github.com/folke/lazy.nvim.git"
    local out = vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "--branch=stable",
        lazyrepo,
        lazypath,
    })
    if vim.v.shell_error ~= 0 then
        vim.api.nvim_echo({
            { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
            { out,                            "WarningMsg" },
            { "\nPress any key to exit..." },
        }, true, {})
        vim.fn.getchar()
        os.exit(1)
    end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    { import = "plugins.ui" },
    { import = "plugins.editor" },
    { import = "plugins.lsp" },
    { import = "plugins.lang" },
    { import = "plugins.vcs" },
})

-- ============================================================================
-- KEYMAPS
-- ============================================================================

-- Navigation: Center screen after half-page movements
vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Half-page down and center" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Half-page up and center" })
vim.keymap.set("n", "<C-o>", "<C-o>zz", { desc = "Jump back and center" })
vim.keymap.set("n", "<C-i>", "<C-i>zz", { desc = "Jump forward and center" })
vim.keymap.set("n", "n", "nzz", { desc = "Next search result and center" })
vim.keymap.set("n", "N", "Nzz", { desc = "Previous search result and center" })

-- Diagnostics: Navigate errors
vim.keymap.set("n", "]e", function()
    vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR })
end, { desc = "Go to next error" })
vim.keymap.set("n", "[e", function()
    vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.ERROR })
end, { desc = "Go to previous error" })
vim.keymap.set("n", "]d", function()
    vim.diagnostic.jump({ count = 1 })
end, { desc = "Go to next diagnostic" })
vim.keymap.set("n", "[d", function()
    vim.diagnostic.jump({ count = -1 })
end, { desc = "Go to previous diagnostic" })
vim.keymap.set("n", "<leader>e", function()
    local _, win = vim.diagnostic.open_float()
    if win then
        vim.api.nvim_set_current_win(win)
    end
end, { desc = "Focus diagnostic float" })

-- Splits
vim.keymap.set("n", "<leader>s", "<cmd>vsplit<CR>", { desc = "Vertical split" })

-- Copy file path to clipboard (relative if possible, absolute otherwise)
vim.keymap.set("n", "<leader>cp", function()
    local abs = vim.fn.expand("%:p")
    local rel = vim.fn.fnamemodify(abs, ":~:.")
    local path = (rel ~= "" and rel ~= abs) and rel or abs
    vim.fn.setreg("+", path)
    print("Copied: " .. path)
end, { desc = "Copy file path to clipboard" })

-- Terminal: Toggle split terminal (opens or closes+deletes the buffer)
local term_buf = nil
local term_win = nil

vim.keymap.set("n", "<C-j>", function()
    -- If window is open, close it and delete the buffer
    if term_win and vim.api.nvim_win_is_valid(term_win) then
        vim.api.nvim_win_close(term_win, true)
        if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
            vim.api.nvim_buf_delete(term_buf, { force = true })
        end
        term_buf = nil
        term_win = nil
        return
    end
    -- Open a new terminal split
    vim.cmd.vnew()
    vim.cmd.term()
    vim.cmd.wincmd("J")
    vim.api.nvim_win_set_height(0, 11)
    term_buf = vim.api.nvim_get_current_buf()
    term_win = vim.api.nvim_get_current_win()
    vim.cmd("startinsert")
end, { desc = "Toggle split terminal" })

local function close_terminal()
    if term_win and vim.api.nvim_win_is_valid(term_win) then
        vim.api.nvim_win_close(term_win, true)
    end
    if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
        vim.api.nvim_buf_delete(term_buf, { force = true })
    end
    term_buf = nil
    term_win = nil
end

vim.keymap.set("t", "<C-j>", close_terminal, { noremap = true, silent = true, desc = "Close terminal buffer" })

-- ============================================================================
-- AUTOCOMMANDS
-- ============================================================================

-- Remove trailing whitespaces
vim.api.nvim_create_autocmd("BufWritePre", {
    pattern = "*",
    command = "%s/\\s\\+$//e",
})
-- Terminal: Disable line numbers in terminal buffers
vim.api.nvim_create_autocmd("TermOpen", {
    group = vim.api.nvim_create_augroup("custom-term-open", { clear = true }),
    callback = function()
        vim.opt_local.number = false
        vim.opt_local.relativenumber = false
    end,
})

-- Markdown: no wrap, otherwise markview skips rendering wide tables
vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("markdown-nowrap", { clear = true }),
    pattern = "markdown",
    callback = function()
        vim.opt_local.wrap = false
    end,
})

-- Force solid background regardless of colorscheme or terminal transparency
vim.api.nvim_create_autocmd("ColorScheme", {
    pattern = "*",
    callback = function()
        local hl = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
        if not hl.bg then
            vim.api.nvim_set_hl(0, "Normal", { bg = "#1d2021" })
        end
    end,
})

-- Highlight yanked text briefly
vim.api.nvim_create_autocmd("TextYankPost", {
    group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
    pattern = "*",
    callback = function()
        vim.highlight.on_yank({ higroup = "IncSearch", timeout = 200 })
    end,
})

-- ============================================================================
-- THEME
-- ============================================================================
vim.o.background = "dark"
local colorscheme_file = vim.fn.stdpath("config") .. "/.colorscheme"
local f = io.open(colorscheme_file, "r")
local saved = f and f:read("*l")
if f then
    f:close()
end
-- Fall back if the saved name is stale or misspelled, instead of failing startup.
if not pcall(vim.cmd.colorscheme, saved or "github_dark") then
    vim.cmd.colorscheme("github_dark")
end

-- Zellij theme sync is handled by zj-theme (lua/plugins/ui/zj-theme.lua).
-- Make light/dark mode available to shell prompts.
local function write_theme_mode()
    local mode_file = vim.fn.expand("~/.config/theme-mode")
    -- Ignore failures (e.g. ~/.config missing on a fresh machine) so startup stays clean.
    pcall(vim.fn.writefile, { vim.o.background == "dark" and "dark" or "light" }, mode_file)
end

vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("write-theme-mode", { clear = true }),
    callback = write_theme_mode,
})

write_theme_mode()
