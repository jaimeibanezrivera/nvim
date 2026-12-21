-- Random ASCII art shown on both sides of the alpha dashboard, but only when
-- the window is wide and tall enough. The art lives in floating windows, so
-- it never touches the dashboard text itself.
local M = {}

-- Columns used by the centered dashboard (menu buttons are 50 wide)
local content_width = 54

local sources = {
  cat = [[
  |\__/,|   (`\
  |_ _  |.--.) )
  ( T   )     /
 (((^_(((/(((_/
]],
  tux = [[
    .--.
   |o_o |
   |:_/ |
  //   \ \
 (|     | )
/'\_   _/`\
\___)=(___/
]],
  coffee = [[
     ) )
    ( (
  ..........
  |        |]
  \        /
   `------'
]],
  cow = [[
 ^__^
 (oo)\_______
 (__)\       )\/\
     ||----w |
     ||     ||
]],
  moon = [[
    _.._
  .' .-'`
 /  /
 |  |
 \  '.___.;
  '._  _.'
     ``
]],
  ghost = [[
   .-.
  (o o)
  | O \
   \   \
    `~~~'
]],
  tree = [[
      *
     /o\
    /o o\
   /o o o\
  /o o o o\
 /o o o o o\
     |||
     |||
]],
  rocket = [[
    /\
   /  \
  |    |
  | () |
  |    |
 /|    |\
/_|____|_\
   /__\
   |  |
]],
}

local arts = {}
for name, text in pairs(sources) do
  local lines = vim.split(text, "\n", { plain = true, trimempty = true })
  local width = 0
  for _, line in ipairs(lines) do
    width = math.max(width, vim.fn.strdisplaywidth(line))
  end
  table.insert(arts, { name = name, lines = lines, width = width, height = #lines })
end
table.sort(arts, function(a, b)
  return a.name < b.name
end)

local floats = {}
-- Remembers the picks for the current dashboard so a resize keeps the same art
local state = { win = nil, buf = nil, left = nil, right = nil }

local function close()
  for _, win in ipairs(floats) do
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
  end
  floats = {}
end

local function set_highlight()
  local comment = vim.api.nvim_get_hl(0, { name = "Comment", link = false })
  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  vim.api.nvim_set_hl(0, "DashArt", { fg = comment.fg, bg = normal.bg })
end

local function fits(art, side, height)
  return art and art.width + 4 <= side and art.height + 2 <= height
end

-- Text of the dashboard line the art should be level with
local anchor_text = "Hi Jaumas"

-- Row (inside the window) where the art should start so it is centered on the
-- anchor line. Falls back to the middle of the window if the line isn't found.
local function art_row(win, buf, art, height)
  local middle = math.floor(height / 2)
  for index, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
    if line:find(anchor_text, 1, true) then
      local topline = vim.fn.getwininfo(win)[1].topline
      middle = index - topline
      break
    end
  end
  local row = middle - math.floor(art.height / 2)
  return math.max(0, math.min(row, height - art.height))
end

local function place(win, buf, art, col, height)
  local art_buf = vim.api.nvim_create_buf(false, true)
  vim.bo[art_buf].bufhidden = "wipe"
  vim.api.nvim_buf_set_lines(art_buf, 0, -1, false, art.lines)
  local float = vim.api.nvim_open_win(art_buf, false, {
    relative = "win",
    win = win,
    row = art_row(win, buf, art, height),
    col = col,
    width = art.width,
    height = art.height,
    style = "minimal",
    focusable = false,
    zindex = 5,
    noautocmd = true,
  })
  vim.wo[float].winhighlight = "Normal:DashArt,NormalFloat:DashArt"
  table.insert(floats, float)
end

local function open(win, buf)
  close()
  if not vim.api.nvim_win_is_valid(win) then
    return
  end

  local width = vim.api.nvim_win_get_width(win)
  local height = vim.api.nvim_win_get_height(win)
  local side = math.floor((width - content_width) / 2)

  if state.buf ~= buf then
    state = { win = win, buf = buf }
  end
  state.win = win

  -- Keep the previous picks if they still fit, otherwise choose new ones
  if not (fits(state.left, side, height) and fits(state.right, side, height)) then
    local candidates = {}
    for _, art in ipairs(arts) do
      if fits(art, side, height) then
        table.insert(candidates, art)
      end
    end
    if #candidates == 0 then
      state.left, state.right = nil, nil
      return
    end
    state.left = table.remove(candidates, math.random(#candidates))
    state.right = #candidates > 0 and candidates[math.random(#candidates)] or state.left
  end

  place(win, buf, state.left, math.floor((side - state.left.width) / 2), height)
  place(win, buf, state.right, width - side + math.floor((side - state.right.width) / 2), height)
end

function M.setup()
  math.randomseed(os.time())
  set_highlight()

  local group = vim.api.nvim_create_augroup("DashArt", { clear = true })

  vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = set_highlight })

  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = "AlphaReady",
    callback = function()
      local win = vim.api.nvim_get_current_win()
      local buf = vim.api.nvim_get_current_buf()
      open(win, buf)

      -- Remove the art when the dashboard buffer goes away
      local buf_group = vim.api.nvim_create_augroup("DashArtBuffer", { clear = true })
      vim.api.nvim_create_autocmd({ "BufWinLeave", "BufUnload" }, {
        group = buf_group,
        buffer = buf,
        callback = close,
      })
    end,
  })

  vim.api.nvim_create_autocmd({ "VimResized", "WinResized" }, {
    group = group,
    callback = function()
      if state.win and vim.api.nvim_win_is_valid(state.win) and vim.api.nvim_win_get_buf(state.win) == state.buf then
        open(state.win, state.buf)
      end
    end,
  })
end

return M
