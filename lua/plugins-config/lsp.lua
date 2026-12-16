local diag = vim.diagnostic

local border_colors = {
    [diag.severity.ERROR] = 'DiagnosticError',
    [diag.severity.WARN] = 'DiagnosticWarn',
    [diag.severity.HINT] = 'DiagnosticHint',
    [diag.severity.INFO] = 'DiagnosticInfo',
}

vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(args)
        local bufnr = args.buf
        require('keys.lsp').set_keymaps(bufnr)

        -- Change disagnostic signs appearance
        diag.config {
            signs = {
                text = {
                    [diag.severity.ERROR] = '󰅚',
                    [diag.severity.WARN] = '󰀪',
                    [diag.severity.HINT] = '󰌶',
                    [diag.severity.INFO] = '',
                },
            },
        }

        vim.o.updatetime = 400
        vim.api.nvim_create_autocmd('CursorHold', {
            buffer = bufnr,

            callback = function()
                local severity = math.huge

                local _, winid = diag.open_float({
                    focusable = false,
                    close_events = { "BufLeave", "CursorMoved", "InsertEnter", "FocusLost" },
                    source = "if_many",
                    prefix = "",
                    scope = "cursor",

                    format = function(diagnostic)
                        severity = math.min(severity, diagnostic.severity)
                        return diagnostic.message
                    end,
                })

                if winid and border_colors[severity] then
                    vim.wo[winid].winhighlight = "FloatBorder:" .. border_colors[severity]
                end
            end,
        })

        vim.diagnostic.config({
            virtual_text = {
                prefix = '',
            },
        })
    end,
})
