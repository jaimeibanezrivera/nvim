return {
  "mfussenegger/nvim-dap",
  dependencies = { "igorlfs/nvim-dap-view" },
  keys = {
    { "<F5>", function() require("dap").continue() end, desc = "Debug: start/continue" },
    { "<F9>", function() require("dap").toggle_breakpoint() end, desc = "Debug: toggle breakpoint" },
    { "<F10>", function() require("dap").step_over() end, desc = "Debug: step over" },
    { "<F11>", function() require("dap").step_into() end, desc = "Debug: step into" },
    { "<F12>", function() require("dap").step_out() end, desc = "Debug: step out" },
    { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
    {
      "<leader>dB",
      function() require("dap").set_breakpoint(vim.fn.input("Condition: ")) end,
      desc = "Conditional breakpoint",
    },
    { "<leader>dq", function() require("dap").terminate() end, desc = "Stop debugging" },
    { "<leader>dv", "<cmd>DapViewToggle<cr>", desc = "Toggle debug view" },
    { "<leader>dw", "<cmd>DapViewWatch<cr>", desc = "Watch expression under cursor" },
  },
  config = function()
    require("dap-view").setup({
      auto_toggle = true, -- open the panel when a session starts, close it when it ends
      virtual_text = { enabled = true, position = "eol" }, -- show variable values next to the code
    })

    vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
    vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn" })
    vim.fn.sign_define("DapStopped", { text = "→", texthl = "DiagnosticOk", linehl = "Visual" })
  end,
}
