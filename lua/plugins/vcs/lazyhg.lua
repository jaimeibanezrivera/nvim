return {
  dir = "~/Software_Development/lazyhg.nvim",
  name = "lazyhg.nvim",
  cmd = "LazyHg",
  keys = {
    {
      "<leader>hv",
      function()
        require("lazyhg").toggle()
      end,
      desc = "Mercurial view (lazyhg)",
    },
  },
}
