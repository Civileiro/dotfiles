-- scrollbar.lua
require("scrollbar").setup({
  scrollbar = {
    visibility = "active",
    thumb = {
      hide_if_all_visible = true,
    },
  },
  providers = {
    gitsigns = true,
  },
})
