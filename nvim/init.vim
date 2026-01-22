" VIM compatibility
" set runtimepath^=~/.vim runtimepath+=~/.vim/after
" let &packpath = &runtimepath
" source ~/.vimrc

source ~/.config/nvim/helix.vim/helix.vim

set exrc
set secure

" General config
" disable elixir in vim-polyglot
let g:polyglot_disabled = ['elixir']

" Easymotion
let g:EasyMotion_keys = 'asdghklqwertyuiopzxcvbnmfj'

lua <<EOF
require'plugins'

-- Plugin config
--Neogit
require'neogit'.setup {
    graph_style = 'unicode',
    integrations = {diffview = true},
    signs = { section = { '', '' }, item = { '', '' }},
    mappings = {popup = {["V"] = "RevertPopup", ["v"] = false}},
    sections = {recent = {folded = false, hidden = false}}
}
-- Diffview
require'diffview'.setup()
-- Treesitter
require'nvim-treesitter.configs'.setup { highlight={ enable=true, disable={'elixir'} } }

-- Set up nvim-cmp.
local cmp = require'cmp'

local has_words_before = function()
  unpack = unpack or table.unpack
  local line, col = unpack(vim.api.nvim_win_get_cursor(0))
  return col ~= 0 and vim.api.nvim_buf_get_lines(0, line - 1, line, true)[1]:sub(col, col):match("%s") == nil
end

local feedkey = function(key, mode)
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(key, true, true, true), mode, true)
end

cmp.setup({
snippet = {
  -- REQUIRED - you must specify a snippet engine
  expand = function(args)
    vim.fn["vsnip#anonymous"](args.body) -- For `vsnip` users.
  end,
},
window = {
  -- completion = cmp.config.window.bordered(),
  -- documentation = cmp.config.window.bordered(),
},
mapping = cmp.mapping.preset.insert({
  ['<C-b>'] = cmp.mapping.scroll_docs(-4),
  ['<C-f>'] = cmp.mapping.scroll_docs(4),
  ['<C-Space>'] = cmp.mapping.complete(),
  ['<C-e>'] = cmp.mapping.abort(),
  ["<Tab>"] = cmp.mapping(function(fallback)
    if cmp.visible() then
      cmp.confirm({ select = true })
    elseif vim.fn["vsnip#available"](1) == 1 then
      feedkey("<Plug>(vsnip-expand-or-jump)", "")
    elseif has_words_before() then
      cmp.complete()
    else
      fallback() -- The fallback function sends a already mapped key. In this case, it's probably `<Tab>`.
    end
  end, { "i", "s", "c" }),
  ['<C-j>'] = cmp.mapping.select_next_item({ behavior = cmp.SelectBehavior.Select }),
  ['<C-k>'] = cmp.mapping.select_prev_item({ behavior = cmp.SelectBehavior.Select }),
  ['<Down>'] = cmp.mapping.select_next_item({ behavior = cmp.SelectBehavior.Select }),
  ['<Up>'] = cmp.mapping.select_prev_item({ behavior = cmp.SelectBehavior.Select }),
}),
sources = cmp.config.sources({
  { name = 'nvim_lsp' },
  { name = 'nvim_lsp_signature_help' },
  { name = 'vsnip' }, -- For vsnip users.
  -- { name = 'luasnip' }, -- For luasnip users.
  -- { name = 'ultisnips' }, -- For ultisnips users.
  -- { name = 'snippy' }, -- For snippy users.
}, {
  {
    name = 'buffer',
    option = {
      get_bufnrs = function()
        return vim.api.nvim_list_bufs()
      end
    }
  },
})
})

-- Set configuration for specific filetype.
cmp.setup.filetype({'sql', 'mysql', 'plsql'}, {
sources = cmp.config.sources({
  { name = 'vim-dadbod-completion' },
}, {
  { name = 'buffer' },
})
})

cmp.setup.filetype('gitcommit', {
sources = cmp.config.sources({
  { name = 'git' }, -- You can specify the `git` source if [you were installed it](https://github.com/petertriho/cmp-git).
}, {
  { name = 'buffer' },
})
})

-- Use buffer source for `/` and `?` (if you enabled `native_menu`, this won't work anymore).
cmp.setup.cmdline({ '/', '?' }, {
mapping = cmp.mapping.preset.cmdline(),
sources = {
  { name = 'buffer' }
}
})

-- Use cmdline & path source for ':' (if you enabled `native_menu`, this won't work anymore).
cmp.setup.cmdline(':', {
mapping = cmp.mapping.preset.cmdline(),
sources = cmp.config.sources({
  { name = 'path' }
}, {
  { name = 'cmdline' }
}),
matching = { disallow_symbol_nonprefix_matching = false }
})

-- Cmp show delay
-- local completionDelay = 200
-- local timer = nil
--
-- function _G.setAutoCompleteDelay(delay)
--   completionDelay = delay
-- end
--
-- function _G.getAutoCompleteDelay()
--   return completionDelay
-- end
--
-- vim.api.nvim_create_autocmd({ "TextChangedI", "CmdlineChanged" }, {
--   pattern = "*",
--   callback = function()
--     if timer then
--       vim.loop.timer_stop(timer)
--       timer = nil
--     end
--
--     timer = vim.loop.new_timer()
--     timer:start(
--       _G.getAutoCompleteDelay(),
--       0,
--       vim.schedule_wrap(function()
--         cmp.complete({ reason = cmp.ContextReason.Auto })
--       end)
--     )
--   end,
-- })

-- Set up lspconfig.
local capabilities = require('cmp_nvim_lsp').default_capabilities()
local lspconfig = require 'lspconfig'
lspconfig.elixirls.setup({
    capabilities = capabilities,
    -- Unix
    cmd = { "/home/jtrantin/Apps/elixir-ls/bin/language_server.sh" },
    settings = {
        elixirLS = {
            dialyzerEnabled = false,
            mixEnv = 'dev'
        }}
    })
lspconfig.ts_ls.setup({
    capabilities = capabilities,
    settings = {
        javascript = {
            format = {
                insertSpaceBeforeFunctionParenthesis=true,
                insertSpaceAfterOpeningAndBeforeClosingNonemptyBraces=true,
                insertSpaceAfterOpeningAndBeforeClosingNonemptyParenthesis=false,
                insertSpaceAfterOpeningAndBeforeClosingJsxExpressionBraces=true,
                insertSpaceAfterOpeningAndBeforeClosingEmptyBraces=true
            }
            },
        typescript = {
            format = {
                insertSpaceBeforeFunctionParenthesis=true,
                insertSpaceAfterOpeningAndBeforeClosingNonemptyBraces=true,
                insertSpaceAfterOpeningAndBeforeClosingNonemptyParenthesis=false,
                insertSpaceAfterOpeningAndBeforeClosingJsxExpressionBraces=true,
                insertSpaceAfterOpeningAndBeforeClosingEmptyBraces=true
            }
            }
        }
    })
lspconfig.eslint.setup({capabilities = capabilities})
lspconfig.tailwindcss.setup({
  settings = {
    tailwindCSS = {
      includeLanguages = {
        plaintext = 'html',
        heex = 'html',
        ['phoenix-heex'] = 'html',
        eelixir = 'html',
        elixir = 'html'
      }
    }
  }
})


-- Trim trailing whitespaces on save
vim.api.nvim_create_autocmd({ "BufWritePre" }, {
  pattern = { "*" },
  command = [[%s/\s\+$//e]],
})

local highlight = {
    "RainbowRed",
    "RainbowYellow",
    "RainbowBlue",
    "RainbowOrange",
    "RainbowGreen",
    "RainbowViolet",
    "RainbowCyan",
}
local hooks = require "ibl.hooks"
-- create the highlight groups in the highlight setup hook, so they are reset
-- every time the colorscheme changes
hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
    vim.api.nvim_set_hl(0, "RainbowRed", { fg = "#E03A00" })
    vim.api.nvim_set_hl(0, "RainbowYellow", { fg = "#E5C600" })
    vim.api.nvim_set_hl(0, "RainbowBlue", { fg = "#26A4FF" })
    vim.api.nvim_set_hl(0, "RainbowOrange", { fg = "#F3AB00" })
    vim.api.nvim_set_hl(0, "RainbowGreen", { fg = "#66D333" })
    vim.api.nvim_set_hl(0, "RainbowViolet", { fg = "#CC45DD" })
    vim.api.nvim_set_hl(0, "RainbowCyan", { fg = "#00CAD7" })
end)

vim.g.rainbow_delimiters = { highlight = highlight }
require("ibl").setup { scope = { highlight = highlight } }

hooks.register(hooks.type.SCOPE_HIGHLIGHT, hooks.builtin.scope_highlight_from_extmark)
-- Setup local highlight plugin
require('local-highlight').setup({
    disable_file_types = {'tex'},
    min_match_len = 1,
    max_match_len = 1000,
    highlight_single_match = true,
    animate = {
      enabled = false
    }
})

          --
require('dropbar').setup({
  bar = {
    enable =
      function(buf, win, _)
        if
          not vim.api.nvim_buf_is_valid(buf)
          or not vim.api.nvim_win_is_valid(win)
          or vim.wo[win].winbar ~= ''
          or vim.fn.win_gettype(win) ~= ''
          or vim.bo[buf].ft == 'help'
        then
          return false
        end

        local stat = vim.uv.fs_stat(vim.api.nvim_buf_get_name(buf))
        if stat and stat.size > 1024 * 1024 then
          return false
        end

        return true
      end,
  }
})

--require('orgmode').setup({
--  org_default_notes_file = '~/org/temp.org',
--})



-- require("codecompanion").setup({
--   adapters = {
--     mistral = function()
--       return require("codecompanion.adapters").extend("ollama", {
--         name = "mistral", -- Give this adapter a different name to differentiate it from the default ollama adapter
--         opts = {
--           vision = true,
--           stream = true,
--           },
--           schema = {
--             model = {
--               default = "mistral:7b",
--             },
--             num_ctx = {
--               default = 8192,
--             },
--             think = {
--               default = false,
--             },
--             keep_alive = {
--               default = '5m',
--             }
--           },
--       })
--     end,
--     qwen34 = function()
--       return require("codecompanion.adapters").extend("ollama", {
--         name = "qwen3", -- Give this adapter a different name to differentiate it from the default ollama adapter
--         opts = {
--           vision = true,
--           stream = true,
--           },
--           schema = {
--             model = {
--               default = "qwen3:4b",
--             },
--             num_ctx = {
--               default = 8192,
--             },
--             think = {
--               default = false,
--             },
--             keep_alive = {
--               default = '5m',
--             }
--           },
--       })
--     end,
--     deepseek = function()
--       return require("codecompanion.adapters").extend("ollama", {
--         name = "deepseek coder", -- Give this adapter a different name to differentiate it from the default ollama adapter
--         opts = {
--           vision = true,
--           stream = true,
--           },
--           schema = {
--             model = {
--               default = "deepseek-coder:6.7b",
--             },
--             num_ctx = {
--               default = 8192,
--             },
--             think = {
--               default = false,
--             },
--             keep_alive = {
--               default = '5m',
--             }
--           },
--       })
--     end
--     },
--   strategies = {
--     chat = {
--       adapter = "mistral",
--     },
--     inline = {
--       adapter = "mistral",
--     },
--   },
-- })
EOF

" some good defaults
syntax on
set mouse=a
set expandtab
set tabstop=2
set shiftwidth=2
set clipboard=unnamedplus
filetype plugin indent on
set omnifunc=syntaxcomplete#Complete
set ignorecase
set smartcase
set splitright
set splitbelow
set wildmode=longest,list,full
set wildmenu
set textwidth=100
set spell
colorscheme gruvbox
set number relativenumber
set signcolumn=auto

" Fire NVIM config
"
if exists('g:started_by_firenvim')
  set textwidth=80
  set guifont=Fira\ Code:h15
endif

let g:firenvim_config = {
    \ 'globalSettings': {
        \ 'alt': 'all',
    \  },
    \ 'localSettings': {
        \ '.*': {
            \ 'cmdline': 'neovim',
            \ 'content': 'text',
            \ 'priority': 0,
            \ 'selector': 'textarea',
            \ 'takeover': 'never',
        \ },
    \ }
\ }
au BufEnter gitlab.dev.altworx.com_*.txt set filetype=markdown
au BufEnter trello.com_*.txt set filetype=markdown

" caret in gnome-terminal
let &t_SI = "\<Esc>[6 q"
let &t_SR = "\<Esc>[4 q"
let &t_EI = "\<Esc>[2 q"

" lazygit integration
if has('nvim') && executable('nvr')
  let $GIT_EDITOR = "nvr -cc split --remote-wait +'set bufhidden=wipe'"
endif

" Set syntax fold method as default
set foldmethod=syntax
" Set indent folding as syntax is not working well for some langs (e.g. Elixir)
" disabled since it seemed to be working just fine last time I checked
autocmd FileType elixir,javascript,javascriptreact setlocal foldmethod=indent
" open 20 fold levels by default
set foldlevelstart=20
" Move swap files
set directory=~/.nvim/swapfiles//

" Fugitive
fun DiffWhitespacesToggle()
    if &diffopt =~ 'iwhiteall'
        set diffopt-=iwhiteall
        echom 'Diff whitespace ignore turned OFF'
    else
        set diffopt+=iwhiteall
        echom 'Diff whitespace ignore turned ON'
    endif
endfun

command! Gn silent! execute "tabnew|G|only"
command! Go silent! execute "G|only"
command! DiffWhitespacesToggle :call DiffWhitespacesToggle()

" Visualize trailing whitespaces
" highlight ExtraWhitespace ctermbg=red guibg=red
" autocmd Syntax * syn match ExtraWhitespace /\s\+$\| \+\ze\t/ containedin=ALL

"FZF settings
let $FZF_DEFAULT_COMMAND = 'ag --hidden --ignore .git -g ""'
let g:fzf_preview_window = 'right:40%' " Disable FZF preview window
let g:fzf_commands_expect = 'alt-enter' " Directly execute commands with alt-enter
let g:fzf_checkout_git_options = '--sort=-committerdate'

" sneak
let g:sneak#s_next = 1

" Format on save
autocmd BufWritePre * lua vim.lsp.buf.format()

" Lightline
set noshowmode
let g:lightline = {
  \   'component_expand' : {
  \     'linter_checking': 'lightline#ale#checking',
  \     'linter_infos': 'lightline#ale#infos',
  \     'linter_warnings': 'lightline#ale#warnings',
  \     'linter_errors': 'lightline#ale#errors',
  \     'linter_ok': 'lightline#ale#ok',
  \   },
  \   'component_type' : {
  \     'linter_checking': 'right',
  \     'linter_infos': 'right',
  \     'linter_warnings': 'warning',
  \     'linter_errors': 'error',
  \     'linter_ok': 'right',
  \   },
  \   'component_function': {
  \       'gitbranch': 'FugitiveHead'
  \     },
  \   'active': {
  \     'left': [
  \                 [ 'mode', 'paste' ],
  \                 [
  \                     'coc_info',
  \                     'coc_hints',
  \                     'coc_errors',
  \                     'coc_warnings',
  \                     'coc_ok',
  \                     'linter_errors',
  \                     'linter_warnings',
  \                     'linter_infos',
  \                     'linter_ok'
  \                 ],
  \                 [
  \                     'coc_status',
  \                     'linter_checking'
  \                 ],
  \                 [ 'readonly', 'filename', 'modified' ]
  \             ],
  \     'right': [ [ 'lineinfo' ],
  \	               [ 'percent' ],
  \                [ 'fileformat', 'fileencoding', 'filetype' ],
  \                [ 'gitbranch' ]]
  \   }
  \ }
let g:lightline#ale#indicator_ok = '✓'

" configure fugitive-gitlab
let g:fugitive_gitlab_domains = {'ssh://gitlab.altworx': 'https://gitlab.dev.altworx.com'}

" COC
command! -nargs=0 Format :call CocAction('format')
call lightline#coc#register()
let g:coc_snippet_next = '<C-l>'

" used below in keybindings
function! s:check_back_space() abort
    let col = col('.') - 1
    return !col || getline('.')[col - 1]  =~# '\s'
endfunction

" Ale
let g:ale_linters = {
 \  'elixir': ['credo'],
 \  'javascript': ['eslint', 'fecs', 'jscs', 'jshint', 'standard', 'xo'],
 \  'javascriptreact': ['eslint', 'fecs', 'jscs', 'jshint', 'standard', 'xo']
 \  }

let g:ale_fixers = {
\   'javascript': ['prettier'],
\   'typescript': ['prettier'],
\   'css': ['prettier'],
\}
let g:ale_javascript_prettier_options = '--config-precedence prefer-file'
let g:ale_fix_on_save = 0

let g:lint_delay = 0
let g:ale_lint_on_text_changed = 0
let g:ale_lint_on_enter = 0
let g:ale_set_loclist = 0
let g:ale_set_quickfix = 0
let g:ale_disable_lsp = 1

" Testing
"xoxo Wojtek Mach
"Fixes test execution in umbrella apps
function! ElixirUmbrellaTransform(cmd) abort
    if match(a:cmd, 'apps/') != -1
        return '(' . substitute(a:cmd, 'mix test\(\s*--no-color\)* apps/\([^/]*/\)', '\cd apps/\2 \&\& mix test\1 \3', '') . ')'
    else
        return a:cmd
    end
endfunction
let g:test#custom_transformations = {'elixir_umbrella': function('ElixirUmbrellaTransform')}
let g:test#transformation = 'elixir_umbrella'

set shell=bash
let test#strategy = "neovim"

command! BufOnly silent! execute "%bd|e#|bd#"

"" Terminals
command! -nargs=0 Vterm :vertical terminal
command! -nargs=0 Hterm :horizontal terminal

" for coc bindings below
function! CheckBackspace() abort
  let col = col('.') - 1
  return !col || getline('.')[col - 1]  =~# '\s'
endfunction

" Custom bindings
let mapleader=" "
let maplocalleader=","
nmap <leader>p :Files<CR>
nmap <leader>c :Commands<CR>
nmap <leader>bb :Buffers<CR>
nmap <leader>bd :bd<CR>
nmap <leader>bl :BLines<CR>
nmap <leader>/ :Ag<CR>
nmap <leader>' :Telescope resume<CR>
nmap <leader>q :q<CR>
nmap <leader>w :w<CR>
nmap <leader>W :noa w<CR>
nmap <leader>l <C-W>l
nmap <leader>h <C-W>h
nmap <leader>j <C-W>j
nmap <leader>k <C-W>k
nmap <leader>o <C-W>o
nmap <leader>O :tabonly<CR>
nmap <leader>Q :tabclose<CR>
nmap <leader>N :tabnew<CR>
" <leader>number to move between windows spacemacs-like
nnoremap <leader>1 :1wincmd w<CR>
nnoremap <leader>2 :2wincmd w<CR>
nnoremap <leader>3 :3wincmd w<CR>
nnoremap <leader>4 :4wincmd w<CR>
nnoremap <leader>5 :5wincmd w<CR>
nnoremap <leader>6 :6wincmd w<CR>
nnoremap <leader>7 :7wincmd w<CR>
nnoremap <leader>8 :8wincmd w<CR>
nnoremap <leader>9 :9wincmd w<CR>
nnoremap <leader>+ :1wincmd w<CR>
nnoremap <leader>ě :2wincmd w<CR>
nnoremap <leader>š :3wincmd w<CR>
nnoremap <leader>č :4wincmd w<CR>
nnoremap <leader>ř :5wincmd w<CR>
nnoremap <leader>ž :6wincmd w<CR>
nnoremap <leader>ý :7wincmd w<CR>
nnoremap <leader>á :8wincmd w<CR>
nnoremap <leader>í :9wincmd w<CR>
nmap <leader>gp <Plug>(GitGutterPreviewHunk)
nmap <leader>gu <Plug>(GitGutterUndoHunk)
nmap <leader>gs <Plug>(GitGutterStageHunk)
nmap <leader>gg :Neogit<CR>
nmap <leader>gd :Gvdiffsplit<CR>
nmap <leader>gD :DiffviewOpen<CR>
nmap <leader>go :Go<CR>
nmap <leader>gn :Gn<CR>
nmap <leader>gb :GBranches<CR>
nmap <leader>gc :Commits<CR>
nmap <leader>gC :DiffviewFileHistory<CR>
nmap <leader>gf :Git fetch<Space>
nmap <leader>gl :LazyGit<CR>
" Better completion behavior for TAB and CR
" inoremap <silent><expr> <TAB>
      \ coc#pum#visible() ? coc#pum#confirm() :
      \ CheckBackspace() ? "\<Tab>" :
      \ coc#refresh()
" inoremap <expr> <C-j> coc#pum#visible() ? coc#pum#next(1) : "\<C-j>"
" inoremap <expr> <C-k> coc#pum#visible() ? coc#pum#prev(1) : "\<C-k>"

autocmd FileType elixir,java,rust,javascript,javascriptreact,typescript,typescriptreact,typescript.tsx,python,markdown nmap gd <cmd>lua vim.lsp.buf.definition()<cr>
autocmd FileType elixir,java,rust,javascript,javascriptreact,typescript,typescriptreact,typescript.tsx,python,markdown nmap gD :vs<CR><cmd>lua vim.lsp.buf.definition()<cr>
autocmd FileType elixir,java,rust,javascript,javascriptreact,typescript,typescriptreact,typescript.tsx,python,markdown nmap K <cmd>lua vim.lsp.buf.hover()<cr>
autocmd FileType elixir,java,rust,javascript,javascriptreact,typescript,typescriptreact,typescript.tsx,python,markdown nmap <leader>t :Telescope lsp_document_symbols symbols_width=60<CR>
autocmd FileType elixir,java,rust,javascript,javascriptreact,typescript,typescriptreact,typescript.tsx,python,markdown nmap <leader>a :CodeActions<CR>
autocmd FileType elixir,java,rust,javascript,javascriptreact,typescript,typescriptreact,typescript.tsx,python,markdown nmap <leader>e :Telescope diagnostics<CR>
autocmd FileType elixir,java,rust,javascript,javascriptreact,typescript,typescriptreact,typescript.tsx,python,markdown nmap <leader>r :Telescope lsp_references<CR>
autocmd FileType elixir,java,rust,javascript,javascriptreact,typescript,typescriptreact,typescript.tsx,python,markdown vmap <leader>f <cmd>lua vim.lsp.buf.format()<CR>
nmap <Leader>fs <Plug>(easymotion-overwin-f)
nmap <Leader>ff <Plug>(easymotion-sn)
nmap <localleader>tt :TestNearest<CR>
nmap <localleader>tr :TestLast<CR>
nmap <localleader>tb :TestFile<CR>
nmap <localleader>ta :TestSuite<CR>
" Normal mode: Copy the relative file path
nnoremap <Leader>yf :let @+ = expand("%")<CR>:echo "Copied path: " . expand("%")<CR>

" Visual mode: Copy relative path + line number
xnoremap <Leader>yf :<C-u>let g:start=line("'<") <bar> let g:end=line("'>") <bar> let @+ = expand("%") . ":" . (g:start == g:end ? g:start : g:start . "-" . g:end) <bar> echo "Copied: " . @+<CR>
imap fd <Esc>
vmap fd <Esc>
tnoremap fd <C-\><C-N>
nmap - :NERDTreeFind<CR>
