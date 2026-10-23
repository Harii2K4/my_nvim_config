return {
    'windwp/nvim-autopairs',
    event = "InsertEnter",
    opts = {
        --to insert closing in insert mode
        fast_wrap = {
            map = "<M-w>",
        }
    },
    dependencies = {
        "hrsh7th/nvim-cmp",
    },
    config = function(_, opts)
        local autopairs = require("nvim-autopairs")
        autopairs.setup(opts)

        -- local cmp = require("cmp")
        -- local cmp_autopairs =
        --     require("nvim-autopairs.completion.cmp")
        --
        -- cmp.event:on(
        --     "confirm_done",
        --     cmp_autopairs.on_confirm_done()
        -- )
    end,

}
