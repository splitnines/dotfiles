-- ============================================================================
-- 01. Global options
-- ============================================================================
vim.g.mapleader = " "

-- Interface
vim.opt.relativenumber = true
vim.opt.number = true
vim.opt.cursorline = true
vim.opt.signcolumn = "yes"
vim.opt.showmode = false
vim.opt.scrolloff = 5
vim.opt.winborder = "single"
vim.opt.fillchars:append("eob: ")

-- Indentation
vim.opt.breakindent = true
vim.opt.smartindent = true
vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4

-- Window behavior
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Editing
vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus"
vim.opt.undofile = true

-- Timing
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300

-- ============================================================================
-- 02. Keymaps
-- ============================================================================
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Turn off search highlight" })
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
vim.cmd("cnoreabbrev Q q")
vim.cmd("cnoreabbrev Q! q!")
vim.cmd("cnoreabbrev Q1 q1")

-- Insert mode navigation
vim.keymap.set("i", "<C-a>", "<C-o>0")
vim.keymap.set("i", "<C-h>", "<Left>")
vim.keymap.set("i", "<C-j>", "<Down>")
vim.keymap.set("i", "<C-k>", "<Up>")
vim.keymap.set("i", "<C-l>", "<Right>")

-- Scroll centering
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")

vim.keymap.set("n", "<C-Space>", "<C-f>", { desc = "Page down" })

vim.keymap.set("n", "<leader>o", ":put _<CR>", { desc = "Insert line below" })
vim.keymap.set("n", "<leader>O", ":put! _<CR>", { desc = "Insert line above" })

-- Buffer navigation
vim.keymap.set("n", "<Tab>", ":bnext<CR>")
vim.keymap.set("n", "<S-Tab>", ":bprevious<CR>")

vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })

vim.keymap.set("v", "<leader>p", "\"_dP", { desc = "Paste without replacing register" })

-- Center search results
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")

-- Move visual selected block
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selected block up" })
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selected block down" })

-- Add date
vim.keymap.set("n", "<leader>ad", function()
    vim.api.nvim_put({ vim.fn.strftime("(%Y-%m-%d)") }, "c", true, true)
end, { desc = "Append date" })

-- ===========================================================================
-- 03. Toggles
-- ===========================================================================

-- Spell ckeck
vim.keymap.set("n", "<leader>ts", function()
    vim.wo.spell = not vim.wo.spell

    if vim.wo.spell then
        vim.opt_local.spelloptions:remove("noplainbuffer")
    end

    vim.notify(vim.wo.spell
        and "Spell check enabled"
        or "Spell check disabled")
end, { desc = "Toggle spell checking" })

-- Gutter
vim.keymap.set("n", "<leader>tg", function()
    local new_state = not vim.wo.number

    vim.wo.number = new_state
    vim.wo.relativenumber = new_state
    vim.wo.signcolumn = new_state and "yes" or "no"

    vim.notify(new_state and "Gutter enabled" or "Gutter disabled")
end, { desc = "Toggle gutter and line numbers" })

-- ============================================================================
-- 04. Autocommands
-- ============================================================================
local editor_group = vim.api.nvim_create_augroup("UserEditor", {})

-- Python
vim.api.nvim_create_autocmd("FileType", {
    group = editor_group,
    pattern = "python",
    command = "setlocal colorcolumn=79",
})

-- XML
vim.api.nvim_create_autocmd("FileType", {
    group = editor_group,
    pattern = "xml",
    command = "setlocal noexpandtab tabstop=2 shiftwidth=2 softtabstop=2",
})

-- Yank highlighting
vim.api.nvim_create_autocmd("TextYankPost", {
    group = editor_group,
    desc = "Highlight yanked text",
    callback = function()
        vim.hl.hl_op()
    end,
})

-- Local file handling
vim.api.nvim_create_autocmd("FileType", {
    group = editor_group,
    desc = "Open local files in Neovim",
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

-- Comment continuation
vim.api.nvim_create_autocmd("FileType", {
    group = editor_group,
    desc = "Disable comment continuation with o/O",
    command = "setlocal formatoptions-=o",
})

-- Cycle through LSP references
local function next_lsp_reference()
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
                    and col < (item.end_col or item.col + 1)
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
end
vim.keymap.set("n", "grr", next_lsp_reference, { desc = "Next LSP reference", })

-- ============================================================================
-- 05. Diagnostics
-- ============================================================================
vim.diagnostic.config({
    severity_sort = true,
    underline = true,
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
    group = editor_group,
    desc = "Show floating diagnostics",
    callback = function()
        vim.diagnostic.open_float({ focus = false })
    end,
})

-- ============================================================================
-- 06. Colorscheme
-- ============================================================================
local statusline_color = { fg = "#3a698f", bg = "#242424", }
local statusline_cap = { fg = "#242424", bg = "#000000", }
local transparent = { bg = "NONE" }
local border = { fg = "#5c6370", bg = "NONE" }
local cursor = { bg = "#1a1a1a" }
local border_link = { link = "FloatBorder" }

local highlights = {
    -- Editor
    Normal                 = transparent,
    SignColumn             = transparent,
    EndOfBuffer            = transparent,

    -- Floating windows
    NormalFloat            = transparent,
    FloatBorder            = border,
    FloatTitle             = border,

    -- Completion
    Pmenu                  = transparent,
    PmenuSel               = { bg = "#2a2a3a", fg = "#ffffff" },
    PmenuBorder            = border_link,

    -- Telescope
    TelescopeNormal        = { link = "NormalFloat" },
    TelescopeBorder        = border_link,
    TelescopePromptBorder  = border_link,
    TelescopeResultsBorder = border_link,
    TelescopePreviewBorder = border_link,
    TelescopeTitle         = { link = "FloatTitle" },

    -- Lazy.nvim
    LazyBackdrop           = transparent,

    -- Cursor
    CursorLine             = cursor,
    CursorLineNr           = { fg = "#abb2bf", bg = cursor.bg },
    CursorLineSign         = cursor,
    CursorLineFold         = cursor,
    ColorColumn            = cursor,

    -- Statusline
    StatusLine             = statusline_color,
    StatusLineNC           = statusline_color,
}

local function set_ui()
    for group, attributes in pairs(highlights) do
        vim.api.nvim_set_hl(0, group, attributes)
    end
end

-- ============================================================================
-- 06. Plugins
-- ============================================================================

-- Gitsigns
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

-- Markdown
local plugin_markdown = {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    keys = {
        {
            "<leader>tm",
            function()
                require("render-markdown").toggle()
            end,
            desc = "Toggle Markdown Render",
        },
    },
    opts = {
        anti_conceal = { enabled = false },
        enabled = false,
    },
}

-- Lualine
local plugin_lualine = {
    "nvim-lualine/lualine.nvim",
    opts = {
        options = {
            globalstatus = true,
            icons_enabled = false,
            component_separators = "",
            section_separators = "",
            theme = {
                normal = { a = statusline_color, b = statusline_color, c = statusline_color },
            },
        },
        sections = {
            lualine_a = {
                { "", type = "stl", color = statusline_cap, padding = 0 },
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
                { "", type = "stl", color = statusline_cap, padding = 0 },
            },
        },
        inactive_sections = {},
    },
}

-- Which-key
local plugin_whichkey = {
    "folke/which-key.nvim",
    event = "VimEnter",
    opts = {
        win = { border = "single" },
        spec = {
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
            { "ys",        desc = "Add surround", },
            { "yss",       desc = "Add surround line", },
            { "yS",        desc = "Add surround with new lines", },
            { "ySS",       desc = "Add surround line with new lines", },
            { "ds",        desc = "Delete surround", },
            { "cs",        desc = "Change surround", },
            { "cS",        desc = "Change surround with new lines", },
            { "S",         desc = "Surround selection",                mode = "v" },
            { "gS",        desc = "Surround selection with new lines", mode = "v" },
        },
    },
}

-- Autopairs
local plugin_autopairs = {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {
        map_cr = false,
    }
}

-- Autocomp
local plugin_autocomp = {
    "splitnines/autocomp.nvim",
    opts = {
        fallback = {
            -- Autocomp owns Enter; delegate normal newlines to nvim-autopairs.
            confirm = function()
                return vim.fn.keytrans(require("nvim-autopairs").autopairs_cr())
            end,
        },
    },
}

-- Telescope
local plugin_telescope = {
    "nvim-telescope/telescope.nvim",
    event = "VeryLazy",

    dependencies = {
        "nvim-lua/plenary.nvim",
        {
            "nvim-telescope/telescope-fzf-native.nvim",
            build = "make",
        },
        -- "nvim-tree/nvim-web-devicons",
        "nvim-telescope/telescope-file-browser.nvim",
        "nvim-telescope/telescope-ui-select.nvim",
    },

    config = function()
        local telescope = require("telescope")
        telescope.setup({
            defaults = {
                initial_mode = "normal",
                preview = {
                    hide_on_startup = true,
                },
                mappings = {
                    i = {
                        ["<C-j>"] = "move_selection_next",
                        ["<C-k>"] = "move_selection_previous",
                        ["<C-h>"] = "which_key",
                        ["<Tab>"] = "move_selection_next",
                        ["<S-Tab>"] = "move_selection_previous",
                    },
                    n = {
                        ["<C-h>"] = "which_key",
                        ["<Tab>"] = "move_selection_next",
                        ["<S-Tab>"] = "move_selection_previous",
                    },
                },
            },
            extensions = {
                ["ui-select"] = require("telescope.themes").get_dropdown(),
                file_browser = {
                    hidden = true,
                    grouped = true,
                    respect_gitignore = false,
                    display_stat = false,
                },
            },
            pickers = {
                man_pages = {
                    sections = { "ALL" },
                    fuzzy = false,
                    prompt_title = "Man Page Search",
                },
                find_files = {
                    hidden = true,
                    no_ignore = true,
                    prompt_title = "Search Files",
                    file_ignore_patterns = {
                        "%.git/",
                        "%.venv/",
                        "__pycache__/",
                        "node_modules/",
                        "%.pytest_cache/",
                        "%.mypy_cache/",
                        "%.ruff_cache/",
                    },
                },
            },
        })

        pcall(telescope.load_extension, "fzf")
        telescope.load_extension("file_browser")
        telescope.load_extension("ui-select")

        local builtin = require("telescope.builtin")
        vim.keymap.set("n", "<leader>sf", builtin.find_files, { desc = "Search files" })
        vim.keymap.set("n", "<leader><leader>", builtin.buffers, { desc = "Current buffers" })
        vim.keymap.set("n", "<leader>sm", builtin.man_pages, { desc = "Search man pages" })
        vim.keymap.set("n", "<leader>sq", builtin.diagnostics, { desc = "Search diagnostics" })
        vim.keymap.set("n", "<leader>sh", builtin.help_tags, { desc = "Search help" })
        vim.keymap.set("n", "\\", telescope.extensions.file_browser.file_browser, { desc = "File browser" })
    end,
}

-- Treesitter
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
            group = vim.api.nvim_create_augroup("UserTreesitter", {}),
            pattern = { "sh", "bash" },
            callback = function()
                vim.treesitter.start()
            end,
        })
    end,
}

-- Lsp
local plugin_lsp = {
    "neovim/nvim-lspconfig",
    dependencies = {
        "williamboman/mason.nvim",
        "williamboman/mason-lspconfig.nvim",
        { "j-hui/fidget.nvim", opts = {} },
    },
    config = function()
        local cfg = vim.lsp.config

        require("mason").setup({
            ui = { border = "rounded", },
        })

        cfg("lua_ls", {
            settings = {
                Lua = {
                    runtime = { version = "LuaJIT" },
                    completion = { callSnippet = "Replace" },
                    diagnostics = { globals = { "vim" } },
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
                fallbackFlags = { "-std=c23", "-D_POSIX_C_SOURCE=200809L" },
            },
        })

        cfg("bashls", {
            settings = {
                bashIde = {
                    shellcheckPath = "",
                    backgroundAnalysisMaxFiles = 0,
                },
            },
        })

        cfg("rust_analyzer", {
            settings = {
                ["rust-analyzer"] = {
                    cargo = { features = "all", },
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

            require("mason-lspconfig").setup({
                ensure_installed = {
                    "lua_ls", "clangd", "bashls", "rust_analyzer", "ruff", "ty",
                },
            })
        })
    end,
}

-- Lint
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

-- Conform
local plugin_conform = {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    opts = {
        formatters_by_ft = {
            lua = { "stylua" },
            c = { "clang-format" },
        },
        format_on_save = {
            timeout_ms = 500,
            lsp_format = "fallback",
        },
    },
}

-- Ui
local plugin_ui = {
    "navarasu/onedark.nvim",
    priority = 1000,
    config = function()
        vim.api.nvim_create_autocmd("ColorScheme", {
            group = vim.api.nvim_create_augroup("UserColors", {}),
            callback = set_ui,
        })

        require("onedark").setup({
            transparent = true,
        })

        require("onedark").load()
    end,
}

-- Surround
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

-- ============================================================================
-- 07. Plugin Manager
-- ============================================================================
-- Lazy.nvim bootstrap
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
    local output = vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "--branch=stable",
        "https://github.com/folke/lazy.nvim.git",
        lazypath,
    })

    if vim.v.shell_error ~= 0 then
        error("Failed to install lazy.nvim:\n" .. output)
    end
end

vim.opt.rtp:prepend(lazypath)

-- Registration
require("lazy").setup({
    spec = {
        -- { "tpope/vim-sleuth" },
        { "splitnines/cisco.nvim" },
        { "splitnines/csv.nvim" },

        plugin_autocomp,
        plugin_autopairs,
        plugin_conform,
        plugin_gitsigns,
        plugin_lint,
        plugin_lsp,
        plugin_lualine,
        plugin_markdown,
        plugin_surround,
        plugin_telescope,
        plugin_treesitter,
        plugin_ui,
        plugin_whichkey,
    },
    -- Keep runtime-generated state out of this one-file config directory.
    lockfile = vim.fn.stdpath("state") .. "/lazy-lock.json",
    ui = {
        border = "rounded",
    },
})

-- NeoMX settings
vim.api.nvim_set_hl(0, 'MailUnread', {
    fg = '#89b4fa',
    bold = true,
})
