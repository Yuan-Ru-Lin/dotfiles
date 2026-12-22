-- ============================================================
-- Options
-- ============================================================
local opt = vim.opt
opt.tabstop     = 4
opt.shiftwidth  = 4
opt.softtabstop = 4
opt.expandtab   = true
opt.splitright  = true
opt.splitbelow  = true

-- ============================================================
-- Global variables (plugin configs)
-- ============================================================
local g = vim.g
g.slime_target                  = "neovim"
g.julia_indent_align_brackets   = 0
g.netrw_banner                  = 0
g.copilot_filetypes             = { ['*'] = true, markdown = false, typst = false, tex = false, }
g.clipboard = {
  name = 'OSC 52',
  copy = {
    ['+'] = require('vim.ui.clipboard.osc52').copy('+'),
    ['*'] = require('vim.ui.clipboard.osc52').copy('*'),
  },
  paste = {
    ['+'] = require('vim.ui.clipboard.osc52').paste('+'),
    ['*'] = require('vim.ui.clipboard.osc52').paste('*'),
  },
}

g.loaded_netrw = 1
g.loaded_netrwPlugin = 1

-- ============================================================
-- Plugins (vim.pack)
-- ============================================================

-- Plugins that load in both Neovim and VSCode extension
vim.pack.add({
  "https://github.com/nvim-treesitter/nvim-treesitter",
  "https://github.com/jpalardy/vim-slime",
  "https://github.com/windwp/nvim-autopairs",
  "https://github.com/tpope/vim-surround",
  "https://github.com/navarasu/onedark.nvim",
  "https://github.com/raivivek/vim-snakemake",
  "https://github.com/JuliaEditorSupport/julia-vim",
  "https://github.com/vim-scripts/indentpython.vim",
  "https://github.com/chomosuke/typst-preview.nvim",
  "https://github.com/kana/vim-textobj-user",
  "https://github.com/sgur/vim-textobj-parameter",
  "https://github.com/lucapette/vim-textobj-underscore",
  "https://github.com/fvictorio/vim-textobj-backticks",
  "https://github.com/glts/vim-textobj-comment",
  "https://github.com/vimlab/split-term.vim",
  "https://github.com/tpope/vim-fugitive",
})

-- Plugins that should NOT load in VSCode extension
if not vim.g.vscode then
  vim.pack.add({
    "https://github.com/neovim/nvim-lspconfig",
    "https://github.com/stevearc/conform.nvim",
    "https://github.com/williamboman/mason.nvim",
    "https://github.com/williamboman/mason-lspconfig.nvim",
    "https://github.com/nvim-tree/nvim-tree.lua",
    "https://github.com/nvim-tree/nvim-web-devicons",
  })
end

-- ============================================================
-- Post-install / post-update hooks
-- ============================================================
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local name = ev.data.spec.name
    if name == "nvim-treesitter" then
      pcall(function() require("nvim-treesitter").update() end)
    elseif name == "mason.nvim" then
      pcall(vim.cmd, "MasonUpdate")
    end
  end,
})

-- ============================================================
-- Plugin setups
-- ============================================================

-- Colorscheme (load early so subsequent highlights apply)
require("onedark").setup({ style = "darker" })
require("onedark").load()

local function typst_hl()
  local set = vim.api.nvim_set_hl

  -- 標題分層：用同色系不同亮度做出階層感
  set(0, "@markup.heading.1.typst", { fg = "#e06c75", bold = true })
  set(0, "@markup.heading.2.typst", { fg = "#d19a66", bold = true })
  set(0, "@markup.heading.3.typst", { fg = "#e5c07b", bold = true })
  set(0, "@markup.heading.4.typst", { fg = "#98c379", bold = true })
  set(0, "@markup.heading.5.typst", { fg = "#56b6c2", bold = true })
  set(0, "@markup.heading.6.typst", { fg = "#61afef", bold = true })

  -- 讓粗體、斜體真的變粗斜（而不是只換顏色）
  set(0, "@markup.strong.typst",  { bold = true })
  set(0, "@markup.italic.typst",  { italic = true })
  set(0, "@markup.underline.typst", { underline = true })
  set(0, "@markup.strikethrough.typst", { strikethrough = true })

  -- raw code 塊用稍深的背景區隔
  set(0, "@markup.raw.typst",       { fg = "#98c379" })
  set(0, "@markup.raw.block.typst", { fg = "#abb2bf", bg = "#2c313a" })

  set(0, "@markup.link.label.typst", { fg = "#61afef", underline = true })
  set(0, "@markup.link.url.typst",   { fg = "#56b6c2", italic = true })
  set(0, "@markup.list.typst",       { fg = "#e06c75" })

  -- math 模式：物理系寫 Typst 的重點
  set(0, "@markup.math.typst", { fg = "#56b6c2" })
  set(0, "@function.typst",         { fg = "#61afef" })       -- #rect(...)、#set(...)
  set(0, "@function.builtin.typst", { fg = "#56b6c2", italic = true })
  set(0, "@keyword.typst",          { fg = "#c678dd", italic = true })
  set(0, "@variable.typst",         { fg = "#e06c75" })
  set(0, "@label.typst",            { fg = "#e5c07b" })       -- <eq:foo>
  set(0, "@punctuation.special.typst", { fg = "#d19a66" })    -- #、$、@
end

vim.api.nvim_create_autocmd("ColorScheme", {
  pattern = "onedark",
  callback = typst_hl,
})
typst_hl()  -- 如果 colorscheme 已經載入了，立即套用一次

local typst_markers = { ".typst-root", ".git" }
require('typst-preview').setup({
  dependencies_bin = {
    tinymist = vim.fn.stdpath('data') .. '/mason/bin/tinymist',
  },
  get_root = function(path_of_main_file)
    return vim.fs.root(path_of_main_file, typst_markers)
      or vim.fs.dirname(vim.fn.fnamemodify(path_of_main_file, ':p'))
  end,
})

-- Autopairs
require("nvim-autopairs").setup({
  check_ts = true,
  fast_wrap = {
    map = '<C-e>',
  },
})

local Rule = require("nvim-autopairs.rule")
local cond = require("nvim-autopairs.conds")
require("nvim-autopairs").add_rules({
  Rule("$", "$", { "tex", "typst", "markdown" }):with_move(cond.done()),
  Rule(" ", " ", { "tex", "typst", "markdown" })
    :with_pair(function(opts)
      local pair = opts.line:sub(opts.col - 1, opts.col)
      return pair == "$$"
    end)
    :with_move(cond.none())
    :with_cr(cond.none())
    :with_del(function(opts)
      local col = vim.api.nvim_win_get_cursor(0)[2]
      local context = opts.line:sub(col - 1, col + 2)
      return context == "$  $"
    end),
})

-- Treesitter
pcall(function()
  require("nvim-treesitter").setup({
    install_dir = vim.fn.stdpath("data") .. "/site",
  })
  require("nvim-treesitter").install({
    "typst", "ocaml", "ocaml_interface",
    "python", "lua", "c", "cpp", "julia",
    "markdown", "markdown_inline", "bash",
  })
end)

vim.api.nvim_create_autocmd("FileType", {
  pattern = {
    "typst", "ocaml", "ocamlinterface",
    "python", "lua", "c", "cpp", "julia", "markdown", "bash",
  },
  callback = function(args)
    vim.treesitter.start()  -- Treesitter highlight
    -- Python uses indentpython.vim; everyone else gets treesitter indent
    if vim.bo[args.buf].filetype ~= "python" then
      vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

-- julia-vim needs matchit loaded
vim.cmd("runtime macros/matchit.vim")

-- Non-VSCode-only plugin setups
if not vim.g.vscode then
  require("nvim-tree").setup({ view = { width = 50 } })
  require("mason").setup()
  require("mason-lspconfig").setup({
    ensure_installed = { "ruff", "tinymist" },
  })

  require("conform").setup({
    formatters = {
      runic = {
        command = "julia",
        args = { "--project=@runic", "-e", "using Runic; exit(Runic.main(ARGS))" },
      },
    },
    formatters_by_ft = {
      julia = { "runic" },
      c = { "clang-format" },
      cpp = { "clang-format" },
      sql = { "sql_formatter" },
      ocaml = { 'ocamlformat' },
    },
    default_format_opts = {
      timeout_ms = 10000,
    },
  })

  vim.keymap.set({ "n", "x" }, "<leader>f", function()
    require("conform").format({
      lsp_fallback = true,
      async = false,
      timeout_ms = 3000,
    })
  end, { desc = "Format buffer or range with Conform" })
end

-- ============================================================
-- Keymaps
-- ============================================================
local km = vim.keymap.set
km('n', '<leader>ev', ':vsplit $MYVIMRC<CR>', { noremap = true, silent = true })
km('n', '<leader>sv', ':source $MYVIMRC<CR>', { noremap = true, silent = true })
km('x', '<<', '<gv', { noremap = true })
km('x', '>>', '>gv', { noremap = true })
km('t', '<S-Space>', '<Space>', { noremap = true })
km('t', '<S-Enter>', '<Enter>', { noremap = true })
km('x', '*', [[y/\V<C-R>=escape(@", '/\')<CR><CR>]], { desc = 'Search selection forward' })
km('x', '#', [[y?\V<C-R>=escape(@", '?\')<CR><CR>]], { desc = 'Search selection backward' })

-- ============================================================
-- Autocmds & commands
-- ============================================================
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'python',
  callback = function()
    km({ 'n', 'i' }, '<F9>', '<Cmd>wa<CR><Cmd>!%:p<CR>',
       { buffer = true, desc = 'Save all & run current file' })
  end,
})

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    -- Clear LSP's formatexpr so `gq` falls back to Vim's built-in wrapping
    vim.bo[args.buf].formatexpr = ""

    -- Enable LSP-based completion (e.g. Pyright's auto-imports)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client:supports_method('textDocument/completion') then
      vim.lsp.completion.enable(true, client.id, args.buf)
    end
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "python", "lua", "c", "cpp", "rust", "text", "tex", "gitcommit" },
  callback = function()
    vim.opt_local.textwidth = 80
  end,
})

vim.lsp.enable({
    -- 'basedpyright',
    'ruff',
    'ocamllsp',
})

vim.lsp.config("tinymist", {
    settings = {
        typstExtraArgs = { "main.typ" },
    },
    root_markers = typst_markers,
})

vim.diagnostic.config({
  virtual_lines = { current_line = true },
  virtual_text = false,
  underline = true,
  severity_sort = true,
})

-- To open links to emails like message://%3C...%3E
vim.keymap.set("n", "gx", function()
  local word = vim.fn.expand("<cWORD>")
  if word:match("^message://") then
    word = word:gsub("<", "%%3C"):gsub(">", "%%3E")
    vim.fn.jobstart({ "open", word }, { detach = true })
  else
    vim.ui.open(word)
  end
end, { desc = "Open URL under cursor" })
