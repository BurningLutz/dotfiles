-- # INITS ####################################################################
-- neovim now defaults to the same random seed, we change it everytime.
math.randomseed(os.time())

local U = require "util"

-- # CONFIG PRIMITIVES ########################################################
local opt = vim.opt
local cmd = vim.cmd
local api = vim.api
local g   = vim.g

-- # UTILS ####################################################################
local function tmcursor(w, h)
  return require "telescope.themes".get_cursor
  { borderchars =
    { prompt  = { "─", "│", " ", "│", "┌", "┐", " ", " " }
    , results = { "─", "│", "─", "│", "├", "┤", "┘", "└" }
    , preview = { "─", "│", "─", "│", "┌", "┐", "┘", "└" }
    }
  , layout_config =
    { width  = w or 120
    , height = h or 20
    }
  , show_line = false
  , include_declaration = false
  }
end

-- # modified from https://github.com/nvim-tree/nvim-tree.lua/wiki/Open-At-Startup
local function open_nvim_tree(data)
  local directory = vim.fn.isdirectory(data.file) == 1

  if not directory then
    return
  end

  cmd.cd(data.file)

  -- open the tree
  require "nvim-tree.api".tree.open()
end

local function mk_select(query, group)
  return function ()
    require "nvim-treesitter-textobjects.select".select_textobject(query, group)
  end
end

local function mk_swap_next(query, group)
  return function ()
    require "nvim-treesitter-textobjects.swap".swap_next(query, group)
  end
end

local function mk_swap_previous(query, group)
  return function ()
    require "nvim-treesitter-textobjects.swap".swap_previous(query, group)
  end
end

-- # PLUGINS ###################################################################
vim.opt.rtp:prepend "~/.local/share/nvim/lazy/lazy.nvim"

require "lazy".setup "plugin-specs"

-- # LUA API EDITOR CONFIG #####################################################
-- diagnostics
vim.diagnostic.config
{ virtual_text = true
, jump =
  { on_jump = function (_, bufnr)
      vim.diagnostic.open_float
      { bufnr = bufnr
      , scope = "cursor"
      , focus = false
      }
    end
  }
}

-- # EDITOR OPTIONS ############################################################
-- I use dark color scheme.
opt.background     = "dark"

-- hide a buffer instead of unloading it.
opt.hidden         = true

-- treat ambiguous-width chars as single width.
opt.ambiwidth      = "single"

-- make completion for command line mode acts like readline.
opt.wildmode       = { "longest", "full" }
-- my favorite completion style.
opt.completeopt    = { "menu", "longest", "noselect" }

-- 24-bits true color.
opt.termguicolors  = true

-- make tab to insert two spaces.
opt.tabstop        = 2
opt.shiftwidth     = 2
opt.expandtab      = true

-- show tab as >-, trailing space as -.
opt.list           = true
opt.listchars      = { tab = ">-", trail = "-", nbsp = "+" }

-- show line number.
opt.number         = true

-- open new pane at right bottom.
opt.splitbelow     = true
opt.splitright     = true

-- swap files cause more trouble.
opt.swapfile       = false
-- reduce updatetime to trigger CursorHold event more frequently.
opt.updatetime     = 100

-- always show sign columns.
opt.signcolumn     = "yes"

-- highlight cursor.
opt.cursorline     = true
opt.cursorcolumn   = true

-- better visual block editing.
opt.mouse          = ""
opt.virtualedit    = "block"

-- session options for auto session.
opt.sessionoptions = { "blank", "buffers", "curdir", "folds", "help", "tabpages", "winsize", "terminal", "localoptions" }

-- let jumplist behaves like a stack and keep viewport.
opt.jumpoptions    = { "stack", "view", "clean" }

-- use inline word diff.
opt.diffopt        = { "internal", "filler", "closeoff", "indent-heuristic", "inline:word", "linematch:40" }
-- # CONFIG VARIABLES ##########################################################
-- # clipboard
g.clipboard =
{ name = "WSL Clipboard"
, copy =
  { ["+"] = "powershell.exe -c $input | set-clipboard"
  , ["*"] = "powershell.exe -c $input | set-clipboard"
  }
, paste =
  { ["+"] = 'powershell.exe -c [Console]::Out.Write($(get-clipboard -raw).replace("`r", ""))'
  , ["*"] = 'powershell.exe -c [Console]::Out.Write($(get-clipboard -raw).replace("`r", ""))'
  }
, cache_enabled = 0
}

-- # disable netrw
g.loaded_netrw = 1
g.loaded_netrwPlugin = 1

-- # neovim builtins.
g.python_indent = { disable_parentheses_indenting = true }
g.pyindent_open_paren = false
g.python_recommended_style = false

-- # vim-autoclose
g.AutoClosePreserveDotReg = false

-- # hybrid.nvim
cmd "silent! colorscheme hybrid"

-- # vim-gitgutter
-- realtime update
g.gitgutter_terminal_reports_focus = false

-- # vim-markdown-toc
g.vmt_auto_update_on_save = false
g.vmt_fence_text = "TOC"
g.vmt_list_item_char = "-"

-- # editorconfig
g.EditorConfig_exclude_patterns = { "fugitive://.*" }

-- avoid conflicts with textobjects
g.no_plugin_maps = true

-- # telescope
api.nvim_create_autocmd(
  { "User" }
, { pattern  = "TelescopePreviewerLoaded"
  , callback = function () vim.wo.wrap = true end
  }
)

-- # nvim-tree
api.nvim_create_autocmd({ "VimEnter" }, { callback = open_nvim_tree })

-- # haskell dump file highlights
cmd "au BufRead *.dump-simpl     set ft=haskell"
cmd "au BufRead *.dump-stg-final set ft=haskell"

-- # lualine
-- lsp progress notification.
api.nvim_create_augroup("lualine_augroup", { clear = true })
api.nvim_create_autocmd(
  "User"
, { group    = "lualine_augroup"
  , pattern  = "LspProgressStatusUpdated"
  , callback = function () require "lualine".refresh() end
  }
)

-- # KEYMAPS ###################################################################
-- completions.
U.unmap { { "i", "s" }, "<Tab>" }
U.unmap { { "i", "s" }, "<S-Tab>" }
U.map { { "i", "s" }, "<A-j>", "<Cmd>lua vim.snippet.jump(1)<CR>" }
U.map { { "i", "s" }, "<A-k>", "<Cmd>lua vim.snippet.jump(-1)<CR>" }
U.map { { "n", "o" }, "(", "[(" }
U.map { { "n", "o" }, ")", "])" }
U.map { "", "<A-n>", ":NvimTreeToggle<CR>" }
-- sub-word movements.
U.map { "", "<A-w>", "<Plug>CamelCaseMotion_w" }
U.map { "", "<A-b>", "<Plug>CamelCaseMotion_b" }
U.map { "", "<A-e>", "<Plug>CamelCaseMotion_e" }
-- tab managements.
U.map { "", "<A-h>", ":tabprevious<CR>" }
U.map { "", "<A-l>", ":tabnext<CR>" }
U.map { "", "<A-t>", ":tabnew<CR>" }
U.map { "", "<A-W>", ":tabclose<CR>" }
-- pane switching.
U.map { "", "<C-h>", "<C-w>h" }
U.map { "", "<C-l>", "<C-w>l" }
U.map { "", "<C-j>", "<C-w>j" }
U.map { "", "<C-k>", "<C-w>k" }
-- most frequently used and lsp.
U.map { "n", "<A-)>", function () vim.diagnostic.jump({ count =  1 }) end }
U.map { "n", "<A-(>", function () vim.diagnostic.jump({ count = -1 }) end }
U.map { "n", "<A-f>", function () require "telescope.builtin".find_files { hidden = true } end }
U.map { "n", "<A-g>", function () require "telescope.builtin".live_grep  { additional_args = { "--hidden" } } end }
U.map { { "n", "v" }, "<A-a>", vim.lsp.buf.code_action }
U.map { "n", "<C-s>", vim.lsp.buf.signature_help }

U.map { "n", "grr", function () require "telescope.builtin".lsp_references(tmcursor()) end }
U.map { "n", "gri", function () require "telescope.builtin".lsp_implementations(tmcursor()) end }
U.map { "n", "grd", ":Telescope diagnostics<CR>" }
U.map { "n", "grs", ":Telescope session-lens<CR>" }
U.map { "n", "gO", ":Telescope lsp_document_symbols<CR>" }
U.map { "n", "gQ", vim.lsp.buf.format }
-- command-line mode readline-style movements.
U.map { "c", "<C-a>", "<Home>" }
U.map { "c", "<C-e>", "<End>" }
U.map { "c", "<C-d>", "<Del>" }
U.map { "c", "<C-b>", "<Left>" }
U.map { "c", "<C-f>", "<Right>" }
U.map { "c", "<A-b>", "<S-Left>" }
U.map { "c", "<A-f>", "<S-Right>" }
-- debugger actions.
-- normal actions
U.map { "n", "<leader>dd", function ()
        local dap = require "dap"
        dap.set_breakpoint()
        dap.continue()
      end
    }
-- inspections.
U.map { "n", "<leader>db", function () require "dap".toggle_breakpoint() end }

-- textobjects selections.
U.map { { "x", "o" }, "af", mk_select "@function.outer" }
U.map { { "x", "o" }, "if", mk_select "@function.inner" }
U.map { { "x", "o" }, "ac", mk_select "@class.outer" }
U.map { { "x", "o" }, "ic", mk_select "@class.inner" }
U.map { "n", "<leader>p", mk_swap_next     "@parameter.inner" }
U.map { "n", "<leader>P", mk_swap_previous "@parameter.inner" }

-- multicursor
U.map { { "x", "n" }, "zc", function ()
  local ns = vim.api.nvim_create_namespace('nvim.multicursor')

  if vim.fn.mode() == "n" then
    vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
    return
  end

  local anchor, cursor = vim.fn.line("v"), vim.fn.line(".")
  local first, last = math.min(anchor, cursor), math.max(anchor, cursor)

  vim.api.nvim_buf_clear_namespace(0, ns, first - 1, last)
  -- leave visual mode by sending an Esc.
  vim.cmd.normal({ args = { vim.keycode("<Esc>") }, bang = true })
end }

-- # COMMANDS ##################################################################
