return {
  "goolord/alpha-nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  config = function()
    local alpha = require("alpha")
    local dashboard = require("alpha.themes.dashboard")

    -- Nerd font icons, built from their codepoints
    local function icon(code)
      return vim.fn.nr2char(code)
    end

    ---------------------------------------------------------------------------
    -- Header with a colour gradient
    ---------------------------------------------------------------------------
    dashboard.section.header.val = {
      [[ _   _  _____  _____ __      __ _____ ___  ___]],
      [[| \ | ||  ___||  _  |\ \    / /|_   _||  \/  |]],
      [[|  \| || |__  | | | | \ \  / /   | |  | .  . |]],
      [[| . ` ||  __| | | | |  \ \/ /    | |  | |\/| |]],
      [[| |\  || |___ \ \_/ /   \  /    _| |_ | |  | |]],
      [[\_| \_/\____/  \___/     \/     \___/ \_|  |_/]],
    }

    local gradient_from = 0x4facfe -- blue
    local gradient_to = 0xf093fb -- pink

    local function mix(a, b, t)
      local function channel(c, shift)
        return bit.band(bit.rshift(c, shift), 0xff)
      end
      local function pick(shift)
        return math.floor(channel(a, shift) + (channel(b, shift) - channel(a, shift)) * t + 0.5)
      end
      return string.format("#%02x%02x%02x", pick(16), pick(8), pick(0))
    end

    local header = dashboard.section.header.val

    -- First and last lines that actually contain the logo
    local first, last
    for i, line in ipairs(header) do
      if line:find("%S") then
        first = first or i
        last = i
      end
    end

    local function set_gradient()
      for i = 1, #header do
        local t = (i - first) / math.max(1, last - first)
        t = math.min(1, math.max(0, t))
        vim.api.nvim_set_hl(0, "AlphaGradient" .. i, { fg = mix(gradient_from, gradient_to, t) })
      end
    end
    set_gradient()
    -- Colorschemes clear custom highlights, so set them again when one loads
    vim.api.nvim_create_autocmd("ColorScheme", { callback = set_gradient })

    local header_hl = {}
    for i = 1, #header do
      header_hl[i] = { { "AlphaGradient" .. i, 0, -1 } }
    end
    dashboard.section.header.opts.hl = header_hl

    ---------------------------------------------------------------------------
    -- Menu
    ---------------------------------------------------------------------------
    dashboard.section.buttons.val = {
      dashboard.button("e", icon(0xea7f) .. "  New file", ":ene <BAR> startinsert <CR>"),
      dashboard.button("f", icon(0xf002) .. "  Find file", ":FzfLua files<CR>"),
      dashboard.button("r", icon(0xf481) .. "  Recently used files", ":FzfLua oldfiles<CR>"),
      dashboard.button("c", icon(0xe615) .. "  Configuration", ":e ~/.config/nvim/init.lua<CR>"),
      dashboard.button("q", "󰩈  Quit Neovim", ":qa<CR>"),
    }

    ---------------------------------------------------------------------------
    -- Layout
    ---------------------------------------------------------------------------
    -- The menu position is computed as if the gap were centered_gap; the extra
    -- gap is taken from the top padding, so only the logo moves up.
    local centered_gap = 3
    local logo_menu_gap = 7

    local function top_padding()
      local content = #dashboard.section.header.val
        + centered_gap
        + #dashboard.section.buttons.val * 2 -- each button has a blank line after it
      local free = vim.api.nvim_win_get_height(0) - content
      return math.max(1, math.floor(free / 2) - (logo_menu_gap - centered_gap))
    end

    dashboard.opts.layout = {
      { type = "padding", val = top_padding },
      dashboard.section.header,
      { type = "padding", val = logo_menu_gap },
      dashboard.section.buttons,
    }

    -- Send config to alpha
    alpha.setup(dashboard.opts)
    -- Disable folding on alpha buffer
    vim.cmd([[autocmd FileType alpha setlocal nofoldenable]])
  end,
}
