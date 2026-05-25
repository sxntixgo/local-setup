" =============================================================================
" .vimrc — Plugin-free Vim config with Catppuccin Mocha theme
" =============================================================================

" -----------------------------------------------------------------------------
" General Settings
" -----------------------------------------------------------------------------

set nocompatible
filetype plugin indent on
syntax on

" Modelines have been used as a code-execution vector; opening a hostile file
" should never run Vim commands embedded in that file.
set nomodeline
set modelines=0

" Line numbers (hybrid: relative + absolute on current line)
set number
set relativenumber

" Indentation: 4 spaces everywhere
set tabstop=4
set shiftwidth=4
set softtabstop=4
set expandtab
set smartindent
set autoindent

" Mouse support
set mouse=a

" System clipboard
set clipboard=unnamedplus

" No swap / backup files (dev container — disposable environment)
set noswapfile
set nobackup
set nowritebackup

" Search behavior
set incsearch
set hlsearch
set ignorecase
set smartcase

" UI polish
set laststatus=2
set noshowmode
set showcmd
set cursorline
set signcolumn=auto
set scrolloff=8
set sidescrolloff=8
set wrap
set linebreak
set wildmenu
set wildmode=longest:full,full
set splitbelow
set splitright
set hidden
set updatetime=300
set timeoutlen=500
set encoding=utf-8
set backspace=indent,eol,start
if has('termguicolors')
    set termguicolors
endif

" -----------------------------------------------------------------------------
" Catppuccin Mocha Colorscheme (highlight commands)
" -----------------------------------------------------------------------------
" Palette reference:
"   Base:     #1e1e2e    Mantle:   #181825    Crust:    #11111b
"   Text:     #cdd6f4    Subtext1: #bac2de    Subtext0: #a6adc8
"   Overlay0: #6c7086    Surface1: #45475a    Surface0: #313244
"   Lavender: #b4befe    Mauve:    #cba6f7    Blue:     #89b4fa
"   Teal:     #94e2d5    Green:    #a6e3a1    Yellow:   #f9e2af
"   Red:      #f38ba8    Pink:     #f5c2e7    Peach:    #fab387

set background=dark

" Base UI
highlight Normal        guifg=#cdd6f4 guibg=#1e1e2e
highlight NormalFloat   guifg=#cdd6f4 guibg=#181825
highlight CursorLine    guibg=#313244 cterm=NONE
highlight CursorLineNr  guifg=#b4befe guibg=#313244
highlight LineNr        guifg=#6c7086
highlight SignColumn    guibg=#1e1e2e
highlight ColorColumn   guibg=#313244
highlight Visual        guibg=#45475a
highlight VertSplit     guifg=#313244 guibg=#1e1e2e
highlight Folded        guifg=#6c7086 guibg=#313244
highlight FoldColumn    guifg=#6c7086 guibg=#1e1e2e
highlight NonText       guifg=#6c7086
highlight SpecialKey    guifg=#6c7086
highlight EndOfBuffer   guifg=#1e1e2e guibg=#1e1e2e

" Popup / completion menu
highlight Pmenu         guifg=#cdd6f4 guibg=#313244
highlight PmenuSel      guifg=#1e1e2e guibg=#89b4fa
highlight PmenuSbar     guibg=#313244
highlight PmenuThumb    guibg=#45475a

" Search
highlight Search        guifg=#1e1e2e guibg=#f9e2af
highlight IncSearch     guifg=#1e1e2e guibg=#fab387
highlight CurSearch     guifg=#1e1e2e guibg=#f38ba8

" Tabs
highlight TabLine       guifg=#6c7086 guibg=#181825
highlight TabLineSel    guifg=#89b4fa guibg=#1e1e2e
highlight TabLineFill   guibg=#181825

" Diff
highlight DiffAdd       guifg=#a6e3a1 guibg=#1e1e2e
highlight DiffChange    guifg=#f9e2af guibg=#1e1e2e
highlight DiffDelete    guifg=#f38ba8 guibg=#1e1e2e
highlight DiffText      guifg=#f9e2af guibg=#45475a

" Messages
highlight ErrorMsg      guifg=#f38ba8 guibg=NONE
highlight WarningMsg    guifg=#f9e2af guibg=NONE
highlight MoreMsg       guifg=#94e2d5
highlight Question      guifg=#89b4fa
highlight Directory     guifg=#89b4fa

" Spelling
highlight SpellBad      guisp=#f38ba8 gui=undercurl
highlight SpellCap      guisp=#f9e2af gui=undercurl
highlight SpellLocal    guisp=#94e2d5 gui=undercurl
highlight SpellRare     guisp=#cba6f7 gui=undercurl

" Syntax
highlight Comment       guifg=#6c7086 gui=italic
highlight Constant      guifg=#fab387
highlight String        guifg=#a6e3a1
highlight Character     guifg=#94e2d5
highlight Number        guifg=#fab387
highlight Boolean       guifg=#fab387
highlight Float         guifg=#fab387
highlight Identifier    guifg=#cdd6f4
highlight Function      guifg=#89b4fa
highlight Statement     guifg=#cba6f7
highlight Conditional   guifg=#cba6f7
highlight Repeat        guifg=#cba6f7
highlight Label         guifg=#f5c2e7
highlight Operator      guifg=#94e2d5
highlight Keyword       guifg=#cba6f7
highlight Exception     guifg=#cba6f7
highlight PreProc       guifg=#f5c2e7
highlight Include       guifg=#cba6f7
highlight Define        guifg=#cba6f7
highlight Macro         guifg=#cba6f7
highlight PreCondit     guifg=#f5c2e7
highlight Type          guifg=#f9e2af
highlight StorageClass  guifg=#f9e2af
highlight Structure     guifg=#f9e2af
highlight Typedef       guifg=#f9e2af
highlight Special       guifg=#f5c2e7
highlight SpecialChar   guifg=#f5c2e7
highlight Tag           guifg=#b4befe
highlight Delimiter     guifg=#cdd6f4
highlight SpecialComment guifg=#6c7086 gui=italic
highlight Debug         guifg=#f5c2e7
highlight Underlined    guifg=#89b4fa gui=underline
highlight Ignore        guifg=#6c7086
highlight Error         guifg=#f38ba8 guibg=NONE
highlight Todo          guifg=#f9e2af guibg=NONE gui=bold
highlight MatchParen    guifg=#1e1e2e guibg=#b4befe gui=bold
highlight Title         guifg=#89b4fa gui=bold

" Statusline base
highlight StatusLine    guifg=#cdd6f4 guibg=#181825
highlight StatusLineNC  guifg=#6c7086 guibg=#181825

" -----------------------------------------------------------------------------
" Statusline — Catppuccin highlight groups
" -----------------------------------------------------------------------------

" Mode colors
highlight StlNormal  guifg=#1e1e2e guibg=#89b4fa gui=bold
highlight StlInsert  guifg=#1e1e2e guibg=#a6e3a1 gui=bold
highlight StlVisual  guifg=#1e1e2e guibg=#cba6f7 gui=bold
highlight StlReplace guifg=#1e1e2e guibg=#f38ba8 gui=bold
highlight StlCommand guifg=#1e1e2e guibg=#fab387 gui=bold
highlight StlTerminal guifg=#1e1e2e guibg=#94e2d5 gui=bold

" Statusline sections
highlight StlFile    guifg=#cdd6f4 guibg=#313244
highlight StlMod     guifg=#f38ba8 guibg=#313244 gui=bold
highlight StlGit     guifg=#f5c2e7 guibg=#181825
highlight StlInfo    guifg=#a6adc8 guibg=#181825
highlight StlPos     guifg=#1e1e2e guibg=#45475a

function! StatuslineMode() abort
    let l:mode = mode()
    if l:mode ==# 'n'
        return ['%#StlNormal#', ' NORMAL ']
    elseif l:mode ==# 'i'
        return ['%#StlInsert#', ' INSERT ']
    elseif l:mode ==# 'v' || l:mode ==# 'V' || l:mode ==# "\<C-v>"
        return ['%#StlVisual#', ' VISUAL ']
    elseif l:mode ==# 'R' || l:mode ==# 'Rv'
        return ['%#StlReplace#', ' REPLACE ']
    elseif l:mode ==# 'c'
        return ['%#StlCommand#', ' COMMAND ']
    elseif l:mode ==# 't'
        return ['%#StlTerminal#', ' TERMINAL ']
    else
        return ['%#StlNormal#', ' ' . l:mode . ' ']
    endif
endfunction

function! GitBranch() abort
    if !exists('b:git_branch') || localtime() - get(b:, 'git_branch_time', 0) > 5
        let l:dir = expand('%:p:h')
        if empty(l:dir)
            let b:git_branch = ''
            let b:git_branch_time = localtime()
            return ''
        endif
        let l:branch = systemlist('git -C ' . shellescape(l:dir) . ' branch --show-current 2>/dev/null')
        let b:git_branch = empty(l:branch) ? '' : l:branch[0]
        let b:git_branch_time = localtime()
    endif
    return b:git_branch
endfunction

function! BuildStatusline() abort
    let [l:mode_hl, l:mode_text] = StatuslineMode()
    let l:stl = ''

    " Mode indicator
    let l:stl .= l:mode_hl . l:mode_text

    " File name
    let l:stl .= '%#StlFile# %f '

    " Modified / readonly flags
    let l:stl .= '%#StlMod#%{&modified ? " [+] " : ""}'
    let l:stl .= '%#StlFile#%{&readonly ? " [RO] " : ""}'

    " Separator — push right side
    let l:stl .= '%='

    " Git branch
    let l:branch = GitBranch()
    if l:branch !=# ''
        let l:stl .= '%#StlGit#  ' . l:branch . ' '
    endif

    " File type
    let l:stl .= '%#StlInfo# %{&filetype !=# "" ? &filetype : "no ft"} '

    " Line:Col and percentage
    let l:stl .= '%#StlPos# %l:%c  %p%% '

    return l:stl
endfunction

set statusline=%!BuildStatusline()

" Invalidate git branch cache on buffer enter
augroup StatuslineGit
    autocmd!
    autocmd FocusGained * if exists('b:git_branch') | unlet b:git_branch | endif
augroup END

" -----------------------------------------------------------------------------
" Key Mappings
" -----------------------------------------------------------------------------

" Leader key
let mapleader = ' '
let maplocalleader = ' '

" Quick save
nnoremap <leader>w :w<CR>

" Quick quit
nnoremap <leader>q :q<CR>

" Buffer navigation
nnoremap <leader>bn :bnext<CR>
nnoremap <leader>bp :bprevious<CR>
nnoremap <leader>bd :bdelete<CR>
nnoremap <Tab> :bnext<CR>
nnoremap <S-Tab> :bprevious<CR>

" Clear search highlights
nnoremap <leader>h :nohlsearch<CR>

" Split navigation with Ctrl + hjkl
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l

" Keep visual selection when indenting
vnoremap < <gv
vnoremap > >gv

" Move selected lines up/down in visual mode
vnoremap J :m '>+1<CR>gv=gv
vnoremap K :m '<-2<CR>gv=gv

" Keep cursor centered when scrolling
nnoremap <C-d> <C-d>zz
nnoremap <C-u> <C-u>zz

" Keep search results centered
nnoremap n nzzzv
nnoremap N Nzzzv

" Y behaves like D and C (yank to end of line)
nnoremap Y y$
