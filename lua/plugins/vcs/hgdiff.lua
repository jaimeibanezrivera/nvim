return {
  dir = "~/Software_Development/hgdiff.nvim",
  name = "hgdiff.nvim",
  cmd = "HgDiff",
  keys = {
    {
      "<leader>hv",
      function()
        require("hgdiff").toggle()
      end,
      desc = "Mercurial diff viewer (hgdiff)",
    },
  },
}
