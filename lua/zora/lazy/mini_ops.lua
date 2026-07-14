return {
    'nvim-mini/mini.operators',
    version = '*',
    config = function()
        require('mini.operators').setup(
            {
                -- Each entry configures one operator.
                -- Replace text with register

                -- Evaluate text and replace with output
                evaluate = { prefix = '', },
                -- Multiply (duplicate) text
                multiply = { prefix = '', },
                -- Sort text
                sort = { prefix = '', },

                replace = {
                    -- NOTE: Default `gr*` LSP mappings are removed
                    prefix = 'gr',

                    -- Whether to reindent new text to match previous indent
                    reindent_linewise = true,
                },
                -- Exchange text regions
                exchange = {
                    prefix = 'gs',

                    -- Whether to reindent new text to match previous indent
                    reindent_linewise = true,
                },
            }


        )
    end
}
