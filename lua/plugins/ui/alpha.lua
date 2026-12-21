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

    local function trim(s)
      return (s:gsub("%s+$", ""))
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
    -- Footer
    ---------------------------------------------------------------------------
    dashboard.section.footer.val = { "Hi Jaumas, welcome to Neovim!" }

    ---------------------------------------------------------------------------
    -- Repo status (Mercurial branch + topic, falls back to git)
    ---------------------------------------------------------------------------
    -- Returns the status text and a highlight group, or nil outside a repo.
    local function repo_status()
      local kind, parts, changed

      vim.fn.system("hg root 2>/dev/null")
      if vim.v.shell_error == 0 then
        kind = "☿"
        local branch = trim(vim.fn.system("hg branch 2>/dev/null"))
        local topic = trim(vim.fn.system("hg log -r . -T '{topic}' 2>/dev/null"))
        parts = { icon(0xe0a0) .. " " .. branch }
        if topic ~= "" then
          table.insert(parts, icon(0xf02b) .. " " .. topic)
        end
        changed = #vim.fn.systemlist("hg status")
      else
        local branch = trim(vim.fn.system("git branch --show-current 2>/dev/null"))
        if branch == "" then
          return nil
        end
        kind = icon(0xf1d3)
        parts = { icon(0xe0a0) .. " " .. branch }
        changed = #vim.fn.systemlist("git status --porcelain")
      end

      if changed == 0 then
        table.insert(parts, icon(0xf00c) .. " clean")
      else
        table.insert(parts, icon(0xf040) .. " " .. changed .. " changed")
      end

      local text = kind .. "  " .. table.concat(parts, "  │  ")
      return text, (changed == 0 and "String" or "WarningMsg")
    end

    ---------------------------------------------------------------------------
    -- Layout
    ---------------------------------------------------------------------------
    -- Four blocks: logo, menu, welcome text and repo status.
    -- The free space in the window is split evenly between them.
    local status, status_hl = repo_status()
    local status_block
    if status then
      status_block = {
        type = "text",
        val = { string.rep("─", vim.fn.strdisplaywidth(status)), status },
        opts = { position = "center", hl = status_hl },
      }
    end

    local blocks = 3 + (status_block and 1 or 0)

    local function gap()
      local content = #dashboard.section.header.val
        + #dashboard.section.buttons.val * 2 -- each button has a blank line after it
        + #dashboard.section.footer.val
        + (status_block and #status_block.val or 0)
      -- one gap above every block, plus one spare line at the bottom
      local free = vim.api.nvim_win_get_height(0) - content - 1
      return math.max(1, math.floor(free / blocks))
    end

    local function space(less)
      return {
        type = "padding",
        val = function()
          return math.max(0, gap() - (less or 0))
        end,
      }
    end

    dashboard.opts.layout = {
      space(),
      dashboard.section.header,
      space(),
      dashboard.section.buttons,
      space(1), -- the last button already adds a blank line below itself
      dashboard.section.footer,
    }
    if status_block then
      table.insert(dashboard.opts.layout, space())
      table.insert(dashboard.opts.layout, status_block)
    end

    -- Send config to alpha
    alpha.setup(dashboard.opts)
    -- Random ASCII art on both sides when the window is big enough
    require("dashart").setup()
    -- Disable folding on alpha buffer
    vim.cmd([[autocmd FileType alpha setlocal nofoldenable]])
  end,
}
