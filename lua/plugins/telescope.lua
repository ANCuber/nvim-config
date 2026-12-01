return {
    "nvim-telescope/telescope.nvim",
    tag = "0.1.8",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = "Telescope",
    -- Loaded on the first press of one of these keys
    keys = {
        { "<leader>ff", function() require("telescope.builtin").find_files() end }, -- search the filename
        { "<leader>fw", function() require("telescope.builtin").live_grep() end }, -- search the word
    },
}
