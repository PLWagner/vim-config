"Vim skips defaults.vim when ~/.vimrc exists; load it explicitly
"(incsearch, showcmd, wildmenu, ruler, restore last cursor position, ...)
unlet! skip_defaults_vim
source $VIMRUNTIME/defaults.vim

let mapleader = ","

filetype plugin indent on  "Activate filetype plugins and indentation

syntax enable
set updatetime=100
set number
set signcolumn=yes  "Always show sign column (gitgutter/ALE) so text doesn't shift
set background=dark
packadd! gruvbox    "opt package: add to runtimepath so lightline finds its autoload theme
colorscheme gruvbox

packadd! matchit    "Better % jumping (ships with Vim)

"Persistent undo
set undofile
set undodir=~/.vim/undo//

"Tab navigation
noremap <silent> <C-H> :tabp<CR>
noremap <silent> <C-L> :tabn<CR>

"Window/View Options
set splitbelow      "Tell new splits open below the active window, not above it:
set splitright      "Tell new vertical open to the right of the active window:
set scrolloff=2     "Minimal number of screen lines to keep above and below the cursor
set showbreak=>\    "String to put at the start of lines that have been wrapped
set sidescrolloff=20    "The minimal number of screen columns to keep to the left and to the right of the cursor if 'nowrap' is set
set wmh=1           "The minimal height of a window when it's not the current window

"Buffer Options
set hidden          "Allow switching away from buffers with unsaved changes
nnoremap <tab> :bn<cr>
nnoremap <S-tab> :bp<cr>
nnoremap <leader>D :bufdo bd<cr>
"the sequence `,d` will delete the current buffer without killing the window
nnoremap <leader>d :bprevious<CR>:bdelete #<CR>

" Show trailing whitepace and spaces before a tab:
augroup ExtraWhitespace
    autocmd!
    autocmd ColorScheme * highlight ExtraWhitespace ctermbg=red guibg=red
    autocmd Syntax * syn match ExtraWhitespace /\s\+$\| \+\ze\t/
augroup END
highlight ExtraWhitespace ctermbg=red guibg=red

"" NerdCommenter config
let g:NERDSpaceDelims = 1

""NERDTree Plugin's Setting
let NERDTreeIgnore=[]
let NERDTreeIgnore+=['.*\~$']
let NERDTreeIgnore+=['.*\.pyc$']
nnoremap <F2> :NERDTreeToggle<CR>

"" Lightline plugin config
set laststatus=2
set noshowmode      "Lightline already shows the mode
let g:lightline = {'colorscheme': 'gruvbox'}

"" fzf.vim config
nnoremap <leader>f :Files<CR>
nnoremap <leader>b :Buffers<CR>
nnoremap <leader>g :Rg<CR>

"" ALE config
let g:ale_fixers = {
\   '*': ['trim_whitespace'],
\   'sh': ['shfmt'],
\   'terraform': ['terraform'],
\}

"" Vimdiff config
set diffopt+=iwhiteall

set bs=2 " Allow backspacing over everything in insert mode

let g:indent_guides_enable_on_vim_startup = 1
