-- ============================================================================
-- Options
-- ============================================================================
vim.g.mapleader = " "
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = "a"
vim.opt.showmode = false
vim.opt.breakindent = true
vim.opt.undofile = true
vim.opt.signcolumn = "yes"
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.scrolloff = 5
vim.opt.cursorline = true
vim.opt.smartindent = true
vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.clipboard = "unnamedplus"
vim.opt.fillchars:append("eob: ")

-- ============================================================================
-- Keymaps
-- ============================================================================
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
-- F1 is Esc because I always typo it
vim.keymap.set("n", "<F1>", "<Nop>", { silent = true })
vim.keymap.set({ "i", "v", "c" }, "<F1>", "<Esc>", { silent = true })
-- Disable page up and page down because I suck at typing
vim.keymap.set({ "n", "i", "v", "c" }, "<PageUp>", "<Nop>")
vim.keymap.set({ "n", "i", "v", "c" }, "<PageDown>", "<Nop>")
-- Remap :w1 and wq1 FFS
vim.cmd("cnoreabbrev w1 w!")
vim.cmd("cnoreabbrev wq1 wq!")
vim.cmd("cnoreabbrev q1 q!")
-- Insert mode navigation
vim.keymap.set("i", "<C-a>", "<C-o>0")
vim.keymap.set("i", "<C-h>", "<Left>")
vim.keymap.set("i", "<C-j>", "<Down>")
vim.keymap.set("i", "<C-k>", "<Up>")
vim.keymap.set("i", "<C-l>", "<Right>")
-- Scroll centering
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")
-- Insert line above/below
vim.keymap.set("n", "<leader>o", ":put _<CR>", { desc = "Insert line below" })
vim.keymap.set("n", "<leader>O", ":put! _<CR>", { desc = "Insert line above" })
-- Buffer navigation
vim.keymap.set("n", "<Tab>", ":bnext<CR>")
vim.keymap.set("n", "<S-Tab>", ":bprevious<CR>")
-- Jump to definition
vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
-- Cycle through LSP references
vim.keymap.set("n", "grr", function()
    local filename = vim.api.nvim_buf_get_name(0)
    local line = vim.fn.line(".")
    local col = vim.fn.col(".")

    vim.lsp.buf.references({ includeDeclaration = false }, {
        on_list = function(options)
            local items = options.items
            if not items or #items == 0 then
                return
            end

            local index = 1

            for i, item in ipairs(items) do
                if item.filename == filename
                    and item.lnum == line
                    and col >= item.col
                    and col < item.end_col
                then
                    index = (i % #items) + 1
                    break
                end
            end

            vim.fn.setloclist(0, {}, " ", options)
            vim.cmd("silent ll " .. index)

            vim.notify(string.format("Reference %d of %d", index, #items))
        end,
    })
end, { desc = "Next LSP reference" })
-- Paste without replacing register
vim.keymap.set("v", "<leader>p", "\"_dP", { desc = "Paste without replacing register" })
-- Center search results
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")
-- add date
local function date()
    return os.date("(%Y-%m-%d)") --[[@as string]]
end

vim.keymap.set("n", "<leader>ad", function()
    vim.api.nvim_put({ date() }, "c", true, true)
end, { desc = "Append date" })

-- ===========================================================================
-- Toggles
-- ===========================================================================
-- Toggle markdown
vim.keymap.set("n", "<leader>tm", function()
    require("lazy").load({ plugins = { "render-markdown.nvim" } })
    local render = require("render-markdown")
    local buf = vim.api.nvim_get_current_buf()
    local is_enabled = vim.b[buf].markdown_render_enabled
    if is_enabled then
        render.disable()
        vim.b[buf].markdown_render_enabled = false
        vim.notify("Markdown rendering disabled", vim.log.levels.INFO)
    else
        render.enable()
        vim.b[buf].markdown_render_enabled = true
        vim.notify("Markdown rendering enabled", vim.log.levels.INFO)
    end
end, { desc = "Toggle Markdown Render" })

-- Toggle spell ckeck
local function allow_plain_spellchecking()
    vim.opt_local.spelloptions:remove("noplainbuffer")
end

vim.keymap.set("n", "<leader>ts", function()
    local new_state = not vim.wo.spell

    if new_state then
        allow_plain_spellchecking()
    end

    vim.wo.spell = new_state
    vim.notify(
        new_state and "Spell check enabled" or "Spell check disabled",
        vim.log.levels.INFO
    )
end, { desc = "Toggle spell checking" })

-- Toggle gutter
vim.keymap.set("n", "<leader>tg", function()
    local new_state = not vim.wo.number

    vim.wo.number = new_state
    vim.wo.relativenumber = new_state
    vim.wo.signcolumn = new_state and "yes" or "no"

    vim.notify(
        new_state and "Gutter enabled" or "Gutter disabled",
        vim.log.levels.INFO
    )
end, { desc = "Toggle gutter and line numbers" })

-- ============================================================================
-- Autocommands
-- ============================================================================
-- File type specific settings
local group = vim.api.nvim_create_augroup("IndentSettings", {})

vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = { "python" },
    callback = function()
        vim.opt_local.colorcolumn = "79"
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = { "xml" },
    callback = function()
        vim.opt_local.expandtab = false
        vim.opt_local.tabstop = 2
        vim.opt_local.shiftwidth = 2
        vim.opt_local.softtabstop = 2
    end,
})

-- Highlight yanked text
vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "Highlight when yanking text",
    group = vim.api.nvim_create_augroup("highlight-yank", {}),
    callback = function()
        vim.hl.hl_op()
    end,
})

-- Open file links in nvim
vim.api.nvim_create_autocmd("FileType", {
    callback = function(args)
        vim.keymap.set("n", "gx", function()
            local target = vim.fn.expand("<cfile>")

            if vim.fn.filereadable(target) == 1 then
                vim.cmd("edit " .. vim.fn.fnameescape(target))
                return
            end

            vim.ui.open(target)
        end, { buffer = args.buf })
    end,
})

-- Do not addcomments with o/O line insert
vim.api.nvim_create_autocmd('FileType', {
    callback = function()
        vim.opt_local.formatoptions:remove('o')
    end
})

-- ============================================================================
-- Diagnostics
-- ============================================================================
vim.diagnostic.config({
    severity_sort = true,
    underline = false,
    float = {
        border = "rounded",
        source = true,
        header = "",
    },
})

vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, {
    desc = "Diagnostics",
})

vim.api.nvim_create_autocmd("CursorHold", {
    callback = function()
        vim.diagnostic.open_float({ focus = false })
    end,
})

-- ============================================================================
-- Completion
-- ============================================================================
vim.opt.pumborder = "rounded"
vim.opt.completeopt = {
    "menuone",
    "noselect",
    "popup",
    "fuzzy",
}


vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)

        if not client or not client:supports_method("textDocument/completion", args.buf) then
            return
        end

        local provider = client.server_capabilities.completionProvider
        if not provider then
            return
        end

        local triggers = provider.triggerCharacters or {}

        for char in ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_"):gmatch(".") do
            if not vim.tbl_contains(triggers, char) then
                table.insert(triggers, char)
            end
        end

        provider.triggerCharacters = triggers

        vim.lsp.completion.enable(true, client.id, args.buf, {
            autotrigger = true,
        })
    end,
})

-- Remove duplicate closing delimiters after header completion
vim.api.nvim_create_autocmd("CompleteDone", {
    callback = function()
        if vim.v.event.reason ~= "accept" then
            return
        end

        local cursor = vim.api.nvim_win_get_cursor(0)
        local row, col = cursor[1], cursor[2]
        local line = vim.api.nvim_get_current_line()
        local before = line:sub(1, col)
        local pair = line:sub(col, col + 1)

        if (pair == ">>" and before:match("^%s*#%s*include%s*<[^>]+>$"))
            or (pair == '""' and before:match('^%s*#%s*include%s*"[^"]+"$'))
        then
            vim.api.nvim_buf_set_text(0, row - 1, col, row - 1, col + 1, {})
        end
    end,
})

-- Completion keymaps
local function popup_key(lhs, visible, normal)
    vim.keymap.set("i", lhs, function()
        return vim.fn.pumvisible() == 1 and visible or normal
    end, { expr = true })
end

-- Dismiss completion
popup_key("<Esc>", "<C-e>", "<Esc>")
popup_key("<C-e>", "<C-e>", "<C-o>$")

-- Navigate completion menu and snippet placeholders
local function completion_tab(key, move, direction)
    vim.keymap.set("i", key, function()
        if vim.fn.pumvisible() == 1 then
            return move
        end

        if vim.snippet.active({ direction = direction }) then
            return ("<Cmd>lua vim.snippet.jump(%d)<CR>"):format(direction)
        end

        return key
    end, { expr = true })
end

completion_tab("<Tab>", "<Down>", 1)
completion_tab("<S-Tab>", "<Up>", -1)

-- Accept completion or insert newline
vim.keymap.set("i", "<CR>", function()
    if vim.fn.pumvisible() == 0 then
        return require("nvim-autopairs").autopairs_cr()
    end

    return vim.keycode(
        vim.fn.complete_info({ "selected" }).selected == -1
        and "<C-n><C-y>" or "<C-y>"
    )
end, { expr = true, replace_keycodes = false })

-- Trigger completion
vim.keymap.set("i", "<C-Space>", function()
    vim.lsp.completion.get()
end, { desc = "Trigger completion" })

-- File path completion
vim.keymap.set("i", "<C-f>", "<C-x><C-f>", {
    desc = "Complete file path",
})

-- ============================================================================
-- Plugin specifications
-- ============================================================================
-- gitsigns.lua
local plugin_gitsigns = {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
        signs = {
            add = { text = "+" },
            change = { text = "~" },
            delete = { text = "-" },
            topdelete = { text = "‾" },
            changedelete = { text = "≈" },
        },
        attach_to_untracked = true,
    },
}

-- lualine.lua
local base = { fg = "#3a698f", bg = "#242424" }
local cap = { fg = "#242424", bg = "#000000" }

local plugin_lualine = {
    "nvim-lualine/lualine.nvim",
    opts = {
        options = {
            globalstatus = true,
            icons_enabled = false,
            component_separators = "",
            section_separators = "",
            theme = {
                normal = { a = base, b = base, c = base },
            },
        },
        sections = {
            lualine_a = {
                { "", type = "stl", color = cap, padding = 0 },
                "mode",
            },
            lualine_b = {},
            lualine_c = {},
            lualine_x = {
                "%t%m%r",
                {
                    "branch",
                    color = { fg = "#b64f58" },
                    padding = { left = 1, right = 0 },
                },
                { "diff", colored = false, },
            },
            lualine_y = { "%L" },
            lualine_z = {
                "%l:%c",
                { "", type = "stl", color = cap, padding = 0 },
            },
        },
        inactive_sections = {},
    },
}

-- whichkey.lua
local plugin_whichkey = {
    "folke/which-key.nvim",
    event = "VimEnter",
    config = function()
        local wk = require("which-key")
        wk.setup({ win = { border = 'single', }, })

        wk.add({
            { "<leader>",  group = "Leader",                           mode = { "n", "v" } },
            { "<leader>s", group = "Search" },
            { "<leader>t", group = "Toggle" },
            { "<leader>w", proxy = "<C-w>",                            group = "Windows" },
            { '"',         group = "Registers" },
            { "`",         group = "Marks" },
            { "g",         group = "Goto" },
            { "z",         group = "Fold / Spell / View" },
            { "[",         group = "Previous" },
            { "]",         group = "Next" },
            -- nvim.surround
            { "ys",        desc = "Add surround", },
            { "yss",       desc = "Add surround line", },
            { "yS",        desc = "Add surround with new lines", },
            { "ySS",       desc = "Add surround line with new lines", },
            { "ds",        desc = "Delete surround", },
            { "cs",        desc = "Change surround", },
            { "cS",        desc = "Change surround with new lines", },
            { "S",         desc = "Surround selection",                mode = "v" },
            { "gS",        desc = "Surround selection with new lines", mode = "v" },
        })
    end,
}

-- autopairs.lua
local plugin_autopairs = {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {
        map_cr = false,
    },
}

-- telescope.lua
local plugin_telescope = {
    "nvim-telescope/telescope.nvim",
    event = "VeryLazy",
    dependencies = {
        "nvim-lua/plenary.nvim",
        {
            "nvim-telescope/telescope-fzf-native.nvim",
            build = "make",
            cond = function()
                return vim.fn.executable("make") == 1
            end,
        },
        "nvim-tree/nvim-web-devicons",
        "nvim-telescope/telescope-file-browser.nvim",
        "nvim-telescope/telescope-ui-select.nvim",
    },
    config = function()
        local telescope = require("telescope")
        telescope.setup({
            extensions = {
                ["ui-select"] = require("telescope.themes").get_dropdown(),
            },
            defaults = {
                mappings = {
                    i = {
                        ["<C-j>"] = "move_selection_next",
                        ["<C-k>"] = "move_selection_previous",
                        ["<C-h>"] = "which_key",
                    },
                    n = { ["<C-h>"] = "which_key", },
                },
            },
            pickers = {
                man_pages = {
                    sections = { "ALL" },
                    fuzzy = false,
                    prompt_title = "Man Page Search",
                },
            },
        })

        pcall(telescope.load_extension, "fzf")
        telescope.load_extension("file_browser")
        telescope.load_extension("ui-select")

        local builtin = require("telescope.builtin")

        vim.keymap.set("n", "<leader>sf", function()
            builtin.find_files({
                hidden = true,
                no_ignore = true,
                file_ignore_patterns = {
                    "%.git/",
                    "%.venv/",
                    "%.__pycache__/",
                    "%.node_modules/",
                    "%.pytest_cache/",
                    "%.mypy_cache/",
                    "%.ruff_cache/",
                },
                previewer = false,
                prompt_title = "Search Files",
            })
        end, { desc = "Search files" })

        vim.keymap.set("n", "<leader><leader>", function()
            builtin.buffers({ previewer = false })
        end, { desc = "Current buffers" })

        vim.keymap.set("n", "\\", function()
            telescope.extensions.file_browser.file_browser({
                hidden = true,
                grouped = true,
                respect_gitignore = false,
                previewer = false,
                display_stat = false,
            })
        end, { desc = "File browser" })

        vim.keymap.set("n", "<leader>sm", builtin.man_pages, { desc = "Search man pages" })
        vim.keymap.set("n", "<leader>sq", builtin.diagnostics, { desc = "Search diagnostics" })
        vim.keymap.set("n", "<leader>sh", builtin.help_tags, { desc = "Search help" })
    end,
}

-- treesitter.lua
local plugin_treesitter = {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
        require("nvim-treesitter").install({
            "bash",
            "c",
            "lua",
            "python",
            "markdown",
        })

        vim.api.nvim_create_autocmd("FileType", {
            pattern = { "sh", "bash" },
            callback = function()
                vim.treesitter.start()
            end,
        })
    end,
}

-- lsp.lua
local plugin_lsp = {
    "neovim/nvim-lspconfig",
    dependencies = {
        "williamboman/mason.nvim",
        "williamboman/mason-lspconfig.nvim",
        { "j-hui/fidget.nvim", opts = {} },
    },
    config = function()
        require("mason").setup({
            ui = { border = "rounded", },
        })
        require("mason-lspconfig").setup({
            ensure_installed = {
                "lua_ls", "clangd", "bashls", "rust_analyzer", "ruff", "ty",
            },
        })

        local cfg = vim.lsp.config

        vim.o.winborder = "single"

        cfg("lua_ls", {
            settings = {
                Lua = {
                    runtime = { version = "LuaJIT" },
                    completion = { callSnippet = "Replace" },
                    diagnostics = { globals = { "vim", "hl" } },
                    workspace = {
                        checkThirdParty = false,
                        library = vim.api.nvim_get_runtime_file("", true),
                    },
                },
            },
        })

        cfg("clangd", {
            cmd = { "clangd", "--background-index", "--clang-tidy" },
            init_options = {
                fallbackFlags = { "-std=c23", "-std=gnu23", "-D_POSIX_C_SOURCE=20089L" },
            },
        })

        cfg("bashls", {
            cmd_env = {
                SHELLCHECK_PATH = "", BACKGROUND_ANALYSIS_MAX_FILES = "0",
            },
            settings = {
                bashIde = {
                    shellcheckPath = "", backgroundAnalysisMaxFiles = 0,
                },
            },
        })

        cfg("rust_analyzer", {
            settings = {
                ["rust-analyzer"] = {
                    cargo = { allFeathures = true, },
                    check = { command = "clippy", },
                },
            },
        })

        cfg("ruff", {
            init_options = {
                settings = {
                    lineLength = 79,
                    lint = { select = { "E", "F", "W" }, },
                },
            },
        })

        cfg("ty", {
            settings = {
                ty = {
                    configuration = {
                        rules = {
                            ["unresolved-reference"] = "warn",
                        },
                    },
                },
            },
        })
    end,
}

-- lint.lua
local plugin_lint = {
    "mfussenegger/nvim-lint",
    config = function()
        local lint = require("lint")

        local shellcheck_group = vim.api.nvim_create_augroup("shellcheck-on-save", {})
        vim.api.nvim_create_autocmd("BufWritePost", {
            desc = "Run ShellCheck after saving a shell script",
            group = shellcheck_group,
            callback = function(args)
                if vim.bo[args.buf].filetype == "sh" then
                    lint.try_lint("shellcheck")
                end
            end,
        })
        vim.api.nvim_create_user_command("ShellCheck", function()
            lint.try_lint("shellcheck")
        end, { desc = "Run ShellCheck on the current buffer" })
    end,
}

-- conform.lua
local clang_config = "--style={BasedOnStyle: LLVM, IndentWidth: 4, "
clang_config = clang_config .. "UseTab: Never, BreakBeforeBraces: Allman}"

local plugin_conform = {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    opts = {
        formatters_by_ft = {
            lua = { "stylua" },
            c = { "clang-format" },
        },
        formatters = {
            stylua = {
                prepend_args = {
                    "--indent-type", "Spaces",
                    "--indent-width", "2",
                },
            },
            ["clang-format"] = {
                prepend_args = {
                    clang_config,
                }
            }
        },
        format_on_save = {
            timeout_ms = 500,
            lsp_format = "fallback",
        },
    },
}

-- ui.lua
local plugin_ui = {
    -- Colorscheme + global UI control
    {
        "navarasu/onedark.nvim",
        priority = 1000,
        config = function()
            require("onedark").setup({
                transparent = true,
            })
            require("onedark").load()

            local function set_ui()
                -- Main editor stays transparent
                vim.api.nvim_set_hl(0, "Normal", { bg = "NONE" })
                vim.api.nvim_set_hl(0, "SignColumn", { bg = "NONE" })
                vim.api.nvim_set_hl(0, "EndOfBuffer", { bg = "NONE" })

                -- Unified popup + border theme
                local popup_bg = "NONE"
                local border_fg = "#5c6370"
                local sel_bg = "#2a2a3a"
                local sel_fg = "#ffffff"

                -- Global float foundation (used by many plugins + LSP hovers)
                vim.api.nvim_set_hl(0, "NormalFloat", { bg = popup_bg })
                vim.api.nvim_set_hl(0, "FloatBorder", { fg = border_fg, bg = popup_bg })
                vim.api.nvim_set_hl(0, "FloatTitle", { fg = border_fg, bg = popup_bg })
                -- Built-in popup menu / completion
                vim.api.nvim_set_hl(0, "Pmenu", { bg = popup_bg })
                vim.api.nvim_set_hl(0, "PmenuSel", { bg = sel_bg, fg = sel_fg })
                vim.api.nvim_set_hl(0, "PmenuBorder", { link = "FloatBorder" })
                -- Telescope
                vim.api.nvim_set_hl(0, "TelescopeNormal", { link = "NormalFloat" })
                vim.api.nvim_set_hl(0, "TelescopeBorder", { link = "FloatBorder" })
                vim.api.nvim_set_hl(0, "TelescopePromptBorder", { link = "FloatBorder" })
                vim.api.nvim_set_hl(0, "TelescopeResultsBorder", { link = "FloatBorder" })
                vim.api.nvim_set_hl(0, "TelescopePreviewBorder", { link = "FloatBorder" })
                vim.api.nvim_set_hl(0, "TelescopeTitle", { link = "FloatTitle" })
                -- Lazy.nvim
                vim.api.nvim_set_hl(0, "LazyBorder", { fg = "#5c6370", bg = popup_bg })
                vim.api.nvim_set_hl(0, "LazyBackdrop", { bg = "NONE" })
                -- Mason.nvim
                vim.api.nvim_set_hl(0, "MasonBorder", { link = "FloatBorder" })
                -- Which-key (new + old group names for compatibility)
                vim.api.nvim_set_hl(0, "WhichKeyFloat", { link = "NormalFloat" })
                -- Cursor line
                vim.api.nvim_set_hl(0, "CursorLine", { bg = "#1a1a1a" })
                vim.api.nvim_set_hl(0, "CursorLineNr", { fg = "#abb2bf", bg = "#1a1a1a", })
                vim.api.nvim_set_hl(0, "CursorLineSign", { bg = "#1a1a1a", })
                vim.api.nvim_set_hl(0, "CursorLineFold", { bg = "#1a1a1a", })
                vim.api.nvim_set_hl(0, "ColorColumn", { bg = "#1a1a1a" })
                -- Statusline (fallback colors)
                vim.api.nvim_set_hl(0, "StatusLine", { fg = "#3a698f", bg = "#242424", })
                vim.api.nvim_set_hl(0, "StatusLineNC", { fg = "#3a698f", bg = "#242424", })
                -- Misspelled words red curly line
            end

            vim.api.nvim_create_autocmd("ColorScheme", {
                callback = set_ui,
            })

            vim.schedule(set_ui)
        end,
    },
}

-- markdown.lua
local plugin_markdown = {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    lazy = true,
    opts = {
        anti_conceal = { enabled = false },
        enabled = false,
    },
}

-- surround.lua
local plugin_surround = {
    {
        "kylechui/nvim-surround",
        event = "VeryLazy",
    },
    {
        "gregorias/nvim-surround-wk",
        dependencies = {
            "kylechui/nvim-surround",
            "folke/which-key.nvim",
        },
        event = "VeryLazy",
        config = true,
    },
}

-- cisco.lua
local plugin_cisco = { { "splitnines/cisco.nvim" } }

-- csv.nvim
local plugin_csv = { { "splitnines/csv.nvim" } }

-- lazy.nvim bootstrap and plugin registration
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "--branch=stable",
        "https://github.com/folke/lazy.nvim.git",
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    spec = {
        { "tpope/vim-sleuth" },
        { "folke/neodev.nvim", opts = {} },

        plugin_gitsigns,
        plugin_lualine,
        plugin_whichkey,
        plugin_autopairs,
        plugin_telescope,
        plugin_treesitter,
        plugin_lsp,
        plugin_lint,
        plugin_conform,
        plugin_ui,
        plugin_markdown,
        plugin_surround,
        plugin_cisco,
        plugin_csv,
    },
    -- Keep runtime-generated state out of this one-file config directory.
    lockfile = vim.fn.stdpath("state") .. "/lazy-lock.json",
    ui = {
        border = "rounded",
    },
})
