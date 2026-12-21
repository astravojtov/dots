" ~/.vimrc
"
" Go: vim-go (команды/формат/тесты) + gopls через vim-lsp + автодополнение asyncomplete.
" Плагины лежат в ~/.vim/pack/plugins/start (vim packages, без менеджера плагинов):
"   vim-go, vim-lsp, asyncomplete.vim, asyncomplete-lsp.vim
" Обновление:  git -C ~/.vim/pack/plugins/start/<имя> pull

" Vim подхватывает defaults.vim только когда ~/.vimrc нет.
" Оставляем стоковое поведение (nocompatible, backspace, hlsearch, mouse, ...).
unlet! skip_defaults_vim
source $VIMRUNTIME/defaults.vim

set encoding=utf-8

" Indentation (smaller tabs)
set tabstop=4
set shiftwidth=4
set softtabstop=4

" Extra spacing between lines (GUI Vim; terminals ignore linespace)
set linespace=3

" Syntax / colors
if has('termguicolors')
  " Foot supports truecolor
  set termguicolors
endif
set background=dark
silent! colorscheme habamax
syntax on
filetype plugin indent on

" Line numbers (and keep diagnostics signs in the number column, no extra gray stripe)
set number
set signcolumn=number

" Allow cursor to move one character past end of line in normal mode
set virtualedit=onemore

" Show current position in file
set ruler
set laststatus=2
set statusline=%f\ %m%r%h%w%=\ [%{&filetype}]\ ln\ %l/%L\ col\ %c\ %p%%

" ---------------------------------------------------------------- vim-go
let g:go_fmt_command          = 'gofumpt'   " формат по :GoFmt
" автоформат на :w делает сам vimrc (s:go_fmt_autosave): в vim-go 2026-08
" go#fmt#update_file ломается на BufWritePre (файл остаётся неформатированным)
let g:go_fmt_autosave         = 0
let g:go_imports_autosave     = 0
let g:go_def_mode             = 'gopls'
let g:go_info_mode            = 'gopls'
let g:go_auto_sameids         = 0           " отключено: конфликтует с LSP highlight (gopls)
let g:go_echo_go_info         = 0           " не дёргать gopls на каждое движение курсора
let g:go_auto_type_info       = 0
let g:go_list_type            = 'quickfix'
let g:go_test_show_name       = 1
" диагностику рисует vim-lsp, чтобы не было дублей от двух gopls
let g:go_diagnostics_enabled  = 0

" Richer Go syntax highlighting (vim-go)
let g:go_highlight_types = 1
let g:go_highlight_fields = 1
let g:go_highlight_functions = 1
let g:go_highlight_function_calls = 1
let g:go_highlight_extra_types = 1
let g:go_highlight_operators = 1
let g:go_highlight_format_strings = 1
let g:go_highlight_build_constraints = 1
let g:go_highlight_generate_tags = 1

" формат по BufWritePre своей функцией: gofumpt через stdin, без потери буфера
function! s:go_fmt_autosave() abort
  if &filetype !=# 'go' || empty(expand('%')) || !filereadable(expand('%'))
    return
  endif
  if !executable('gofumpt')
    return
  endif

  let l:src = join(getline(1, '$'), "\n") . "\n"
  let l:out = system('gofumpt', l:src)
  if v:shell_error || empty(l:out) || l:out ==# l:src
    if v:shell_error
      echohl WarningMsg
      echomsg 'gofumpt: файл не отформатирован (см. :GoFmt для деталей)'
      echohl None
    endif
    return
  endif

  let l:lines = split(l:out, "\n")
  if !empty(l:lines) && l:lines[-1] ==# ''
    call remove(l:lines, -1)
  endif

  let l:view = winsaveview()
  silent keepjumps %delete _
  call setline(1, l:lines)
  call winrestview(l:view)
endfunction

if executable('gofumpt')
  augroup vimrc_go_fmt
    autocmd!
    autocmd BufWritePre *.go call s:go_fmt_autosave()
  augroup END
endif

" --------------------------------------------------------------- vim-lsp
let g:lsp_diagnostics_enabled                = 1
let g:lsp_diagnostics_echo_cursor            = 1
let g:lsp_diagnostics_signs_enabled          = 1
let g:lsp_diagnostics_float_cursor           = 0
let g:lsp_diagnostics_virtual_text_enabled   = 0
let g:lsp_document_highlight_enabled         = 1
let g:lsp_signature_help_enabled             = 1
let g:lsp_completion_documentation_enabled   = 1
let g:lsp_preview_float                      = 1
let g:lsp_insert_text_enabled                = 1
let g:lsp_text_edit_enabled                  = 1

function! s:gopls_bin() abort
  if executable('gopls')
    return 'gopls'
  endif
  for l:path in [expand('~/go/bin/gopls'), expand('~/sdk/go/bin/gopls')]
    if executable(l:path)
      return l:path
    endif
  endfor
  return ''
endfunction

let s:gopls = s:gopls_bin()

if !empty(s:gopls)
  augroup vimrc_lsp_gopls
    autocmd!
    autocmd User lsp_setup call lsp#register_server({
          \ 'name': 'gopls',
          \ 'cmd': [s:gopls],
          \ 'allowlist': ['go', 'gomod', 'gowork', 'gotmpl'],
          \ 'workspace_config': {
          \   'gopls': {
          \     'completeUnimported': v:true,
          \     'usePlaceholders': v:false,
          \     'staticcheck': v:false,
          \   },
          \ },
          \ })
  augroup END
else
  autocmd VimEnter * echohl WarningMsg
        \ | echomsg 'vimrc: gopls не найден в PATH (go install golang.org/x/tools/gopls@latest)'
        \ | echohl None
endif

" clangd (C/C++)
if executable('clangd')
  augroup vimrc_lsp_clangd
    autocmd!
    autocmd User lsp_setup call lsp#register_server({
          \ 'name': 'clangd',
          \ 'cmd': ['clangd', '--background-index'],
          \ 'allowlist': ['c', 'cpp', 'objc', 'objcpp'],
          \ })
  augroup END
endif

" rust-analyzer (Rust)
if executable('rust-analyzer')
  augroup vimrc_lsp_rust
    autocmd!
    autocmd User lsp_setup call lsp#register_server({
          \ 'name': 'rust-analyzer',
          \ 'cmd': ['rust-analyzer'],
          \ 'allowlist': ['rust'],
          \ })
  augroup END
endif

" typescript-language-server (JavaScript/TypeScript)
if executable('typescript-language-server')
  augroup vimrc_lsp_ts
    autocmd!
    autocmd User lsp_setup call lsp#register_server({
          \ 'name': 'typescript-language-server',
          \ 'cmd': ['typescript-language-server', '--stdio'],
          \ 'allowlist': ['javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'typescript.tsx', 'javascript.jsx'],
          \ })
  augroup END
endif

" vue-language-server (Vue)
if executable('vue-language-server')
  augroup vimrc_lsp_vue
    autocmd!
    autocmd User lsp_setup call lsp#register_server({
          \ 'name': 'vue-language-server',
          \ 'cmd': ['vue-language-server', '--stdio'],
          \ 'allowlist': ['vue'],
          \ })
  augroup END
endif

function! s:on_lsp_buffer_enabled() abort
  setlocal signcolumn=number
  if exists('+tagfunc')
    setlocal tagfunc=lsp#tagfunc
  endif

  " Common LSP mappings (Go/C/C++/Rust/JS/TS/Vue)
  nmap <buffer> <leader>rn <plug>(lsp-rename)
  nmap <buffer> <leader>ca <plug>(lsp-code-action)
  nmap <buffer> gr         <plug>(lsp-references)
  nmap <buffer> gi         <plug>(lsp-implementation)
  nmap <buffer> gt         <plug>(lsp-type-definition)
  nmap <buffer> [g         <plug>(lsp-previous-diagnostic)
  nmap <buffer> ]g         <plug>(lsp-next-diagnostic)
  nnoremap <buffer> <leader>ch :LspHover<CR>

  " For C/C++/Rust/JS/TS/Vue use LSP for definition/hover. For Go keep vim-go (tag stack).
  if &filetype !=# 'go'
    nmap <buffer> gd <plug>(lsp-definition)
    nmap <buffer> gD <plug>(lsp-declaration)
    nnoremap <buffer> K :LspHover<CR>
  endif
endfunction

augroup vimrc_lsp_buffer
  autocmd!
  autocmd User lsp_buffer_enabled call s:on_lsp_buffer_enabled()
augroup END

" ----------------------------------------------------------- asyncomplete
let g:asyncomplete_auto_popup    = 1
let g:asyncomplete_auto_completeopt = 0
let g:asyncomplete_popup_delay   = 150
" первый вариант в списке подсвечен (Enter — принять), но текст не вставляется автоматически
set completeopt=menuone,noinsert

" <C-n>/<C-p> — навигация по попапу (встроенное поведение Vim),
" <C-space> — принудительно показать/обновить список.
imap <C-space> <Plug>(asyncomplete_force_refresh)
imap <C-@>     <Plug>(asyncomplete_force_refresh)   " во многих терминалах <C-space> приходит как <C-@>
" <CR>: выбрали элемент — вставить его, иначе просто перевод строки.
inoremap <expr> <CR> pumvisible()
      \ ? (complete_info(['selected']).selected < 0 ? "\<C-e>\<CR>" : "\<C-y>")
      \ : "\<CR>"

" --- fzf (file picker inside vim) ---
" Use fzf from system package
set rtp+=/usr/bin/fzf
set rtp+=/usr/share/doc/fzf/examples

" Ctrl+P: open fzf file picker with preview, open selected file in current buffer
nnoremap <silent> <C-p> :call fzf#run(fzf#wrap({
      \ 'source': 'find . -type f -not -path "*/.git/*"',
      \ 'options': '--preview "sed -n 1,200p -- {} 2>/dev/null" --preview-window=right:60%:wrap',
      \ 'sink': 'edit'
      \ }))<CR>

" --- insert mode movement (Ctrl+hjkl) ---
inoremap <C-h> <Left>
inoremap <C-j> <Down>
inoremap <C-k> <Up>
inoremap <C-l> <Right>

" --- readable LSP/same-id highlight (no blinding white) ---
augroup vimrc_lsp_highlight
  autocmd!
  autocmd User lsp_buffer_enabled call s:setup_lsp_highlights()
  autocmd ColorScheme * call s:setup_lsp_highlights()
augroup END

function! s:setup_lsp_highlights() abort
  " vim-lsp uses lspReference (linked to CursorColumn by default)
  highlight lspReference term=underline cterm=underline gui=underline
  highlight goSameId term=underline cterm=underline gui=underline
endfunction

call s:setup_lsp_highlights()

" --- git diff (open in a vertical terminal split) ---
" :Gdiff            -> git diff (whole repo)
" :Gdiff --staged   -> staged changes
" :Gdiff -- %       -> diff for current file
command! -nargs=* Gdiff vert terminal ++norestore git diff <args>

" --- system clipboard ---
" vim-gtk3 (+clipboard): use system clipboard for all yanks/pastes.
" plain vim without +clipboard (Wayland): sync yanks to wl-copy.
if has('clipboard')
  set clipboard=unnamedplus
elseif executable('wl-copy') && executable('wl-paste')
  function! s:WlCopyYank() abort
    if v:event.operator ==# 'y'
      silent call system('wl-copy --type text/plain', getreg(v:event.regname ==# '' ? '"' : v:event.regname))
    endif
  endfunction

  augroup wl_clipboard
    autocmd!
    autocmd TextYankPost * call s:WlCopyYank()
  augroup END

  " Paste from system clipboard in normal mode
  nnoremap <silent> <leader>p :let @"=substitute(system('wl-paste --no-newline'), "\r", "", "g")<CR>p
  nnoremap <silent> <leader>P :let @"=substitute(system('wl-paste --no-newline'), "\r", "", "g")<CR>P
endif

" --- restore last session when vim is started without file/folder args ---
let s:last_session = expand('~/.vim/last_session.vim')

augroup vimrc_last_session
  autocmd!
  autocmd StdinReadPre * let s:std_in = 1
  autocmd VimLeavePre * if argc() == 0 && !exists('s:std_in') | execute 'silent! mksession! ' . fnameescape(s:last_session) | endif
  autocmd VimEnter * nested if argc() == 0 && !exists('s:std_in') && filereadable(s:last_session) | execute 'silent! source ' . fnameescape(s:last_session) | endif
augroup END
