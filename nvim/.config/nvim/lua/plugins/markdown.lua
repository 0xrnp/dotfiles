-- LazyVim's lang.markdown extra turns off heading icons and checkboxes, which leaves
-- render-markdown looking almost like raw text. Re-enable them. Toggle with <leader>um.
return {
  "MeanderingProgrammer/render-markdown.nvim",
  opts = {
    heading = {
      icons = { "\u{F0CA1} ", "\u{F0CA3} ", "\u{F0CA5} ", "\u{F0CA7} ", "\u{F0CA9} ", "\u{F0CAB} " },
      width = "block",
      left_pad = 1,
      right_pad = 1,
    },
    code = {
      left_pad = 1,
      border = "thin",
    },
    checkbox = {
      enabled = true,
    },
    pipe_table = {
      preset = "round",
    },
  },
}
