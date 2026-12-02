vim.pack.add({
    { src = "https://github.com/folke/tokyonight.nvim", name = "tokyonight" },
})

require("tokyonight").setup({
    style = "night",
    styles = {
        comments = { italic = false },
        keywords = { italic = false },
    },
})

vim.cmd.colorscheme "tokyonight"
