set re=1 " syntax highlightが重くならないための設定 (TODO: 外して重さを計測する)
" 検索 {{{
set incsearch
set hlsearch
" }}}
" ファイル処理  {{{
set encoding=utf-8
set fileencodings=ucs-bom,utf-8,iso-2022-jp,cp932,euc-jp,default,latin1
set fileencoding=utf-8
" set backupdir=$HOME/.vim/backup
set nobackup
set directory=$HOME/.vim/swp
set tags=tags;
" }}}
" 操作性  {{{
" マッピングは待ち続け、キーコードだけ 100ms でタイムアウト
set notimeout ttimeout ttimeoutlen=100
set vb t_vb=
set backspace=indent,eol,start
set ignorecase
set hidden
imap <F1> <Esc>
map <F1> <Esc>
"}}}
" Plugins (vim-plug)  {{{
" plug.vim が無ければ取得する (curl が無い・オフラインなら plugin なしで起動)
let s:plug_vim = expand('~/.vim/autoload/plug.vim')
if !filereadable(s:plug_vim) && executable('curl')
  silent execute '!curl -fsSLo ' . shellescape(s:plug_vim) . ' --create-dirs'
  \ 'https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
endif

if filereadable(s:plug_vim)
  call plug#begin('~/.vim/plugged')
  " My Plugins here: {{{
  Plug 'tpope/vim-fugitive'
  Plug 'ctrlpvim/ctrlp.vim'
  Plug 'flazz/vim-colorschemes'
  Plug 'mattn/vim-gist'
  Plug 'mattn/webapi-vim'
  Plug 'tpope/vim-endwise'
  Plug 'tomtom/tcomment_vim'
  Plug 'Shougo/neocomplete.vim'
  Plug 'vim-scripts/sudo.vim'
  Plug 'Shougo/neosnippet.vim'
  Plug 'Shougo/neosnippet-snippets'
  Plug 'osyo-manga/vim-stargate'
  Plug 'Shougo/unite.vim'
  Plug 'Shougo/unite-outline'
  "Plug '2GMon/mikutter_mode.vim'
  Plug 'zwpp/mikutter_mode.vim'
  Plug 'thinca/vim-quickrun'
  Plug 'itchyny/lightline.vim'
  Plug 'haya14busa/incsearch.vim'
  Plug 'vim-ruby/vim-ruby'
  Plug 'vim-jp/vimdoc-ja'
  Plug 'dart-lang/dart-vim-plugin'
  Plug 'shiracamus/vim-syntax-x86-objdump-d'
  Plug 'Shougo/vinarise.vim'
  Plug 'Shougo/vimproc.vim', { 'do': 'make' }
  Plug 'tpope/vim-surround'
  Plug 'kana/vim-textobj-user'
  Plug 'kana/vim-operator-user'
  Plug 'kana/vim-textobj-line'
  Plug 'emonkak/vim-operator-comment'
  Plug 'ngmy/vim-rubocop'
  Plug 'osyo-manga/vim-reunions'
  Plug 'osyo-manga/vim-marching', { 'for': ['c', 'cpp'] }
  " }}}
  call plug#end() " filetype plugin indent on / syntax enable もここで行われる

  " 未インストールの plugin があれば起動時に入れる
  augroup vimrc_plug
    autocmd!
    autocmd VimEnter * if len(filter(values(g:plugs), '!isdirectory(v:val.dir)'))
    \ | PlugInstall --sync | source $MYVIMRC
    \ | endif
  augroup END
else
  filetype plugin indent on
endif
" }}}
" 画面表示 {{{
syntax on	" 色分け
set number	" 行番号
set shiftwidth=4
set tabstop=4
" colorscheme railscasts
silent! colorscheme molokai
set list
let &listchars="tab:\u21e5 ,trail:\u02fd,eol:\u21b2,extends:»,precedes:«,nbsp:%"
set cursorline
set cursorcolumn
set ambiwidth=double
" ambiwidth=double だと Powerline/Nerd Font 記号 (私用領域) まで2幅になるので1幅に戻す
" (setcellwidths は 8.2.1535 以降)
if exists('*setcellwidths')
  call setcellwidths([[0xe0a0, 0xe0d7, 1]])
endif
set showcmd
set laststatus=2
" }}}
let $DOTVIM = $HOME . '/.vim'
" 存在するディレクトリだけ path に追加する (環境ごとに無いものは無視)
" (再読み込みで重複しないよう起動時のみ)
for s:dir in has('vim_starting') ? [
\   '/usr/local/include',
\   expand('~/ETrobo/ev3rt/hrp2/workspace/common/lib/libcpp-ev3/include'),
\   expand('~/ETrobo/ev3rt/hrp2/target/ev3_gcc/api/include'),
\ ] : []
  if isdirectory(s:dir)
    let &path .= ',' . s:dir
  endif
endfor
unlet! s:dir
" NeoComplete{{{

let g:neocomplete#enable_at_startup = 1
let g:neocomplete#enable_ignore_case = 1
let g:neocomplete#enable_smart_case = 1
if !exists('g:neocomplete#keyword_patterns')
    let g:neocomplete#keyword_patterns = {}
endif
let g:neocomplete#keyword_patterns._ = '\h\w*'
let g:neocomplete#keyword_patterns.c = '\h\w*\|#\w*'
let g:neocomplete#auto_completion_start_length = 2
if !exists('g:neocomplete#force_omni_input_patterns')
    let g:neocomplete#force_omni_input_patterns = {}
endif
let g:neocomplete#force_omni_input_patterns.ruby = '[^. *\t]\.\w*\|\h\w*::'
" Plugin keymap"{{{
inoremap <expr><S-TAB> pumvisible() ? "\<C-p>" : "\<S-TAB>"
inoremap <expr><Space> pumvisible() ? neocomplete#close_popup() : "\<Space>"
" inoremap <expr><CR> pumvisible() ? neocomplete#close_popup() : "\<CR>""}}}

" Define dictionary."{{{
let g:neocomplete#sources#dictionary#dictionaries = {
\		'default' : '',
\		'c' : $DOTVIM.'/dict/c.dict',
\		'ruby' : $DOTVIM.'/dict/ruby.dict',
\	}"}}}

augroup vimrc_filetype
  autocmd!
  autocmd FileType c setlocal dictionary=~/.vim/dict/c.dict
  autocmd FileType c setlocal omnifunc=ccomplete#Complete
  autocmd FileType whitespace setlocal nolist nocursorline nocursorcolumn
augroup END
inoremap <expr><C-h> neocomplete#smart_close_popup()."\<C-h>"
inoremap <expr><BS> neocomplete#smart_close_popup()."\<C-h>"
" }}}
" NeoSnippet{{{
" Plugin key-mappings."{{{
imap <C-k>     <Plug>(neosnippet_expand_or_jump)
smap <C-k>     <Plug>(neosnippet_expand_or_jump)
xmap <C-k>     <Plug>(neosnippet_expand_target)
"}}}

" SuperTab like snippets behavior.{{{
imap <expr><TAB> neosnippet#expandable_or_jumpable() ?
\ "\<Plug>(neosnippet_expand_or_jump)"
\: pumvisible() ? "\<C-n>" : "\<TAB>"
smap <expr><TAB> neosnippet#expandable_or_jumpable() ?
\ "\<Plug>(neosnippet_expand_or_jump)"
\: "\<TAB>"
"}}}
" For snippet_complete marker."{{{
if has('conceal')
  set conceallevel=2 concealcursor=i
endif
"}}}
let s:my_snippet = '~/.vim/mysnippet/'
let g:neosnippet#snippets_directory = s:my_snippet
"}}}
" Quickrun{{{
let g:quickrun_config = {
\   '*': {'runmode': 'async:remote:vimproc'},
\ }
let g:quickrun_config.cpp = {
\   'cmdopt': '-std=c++14'
\ }
"}}}
"lightline{{{
let g:lightline = {
      \ 'separator': { 'left': "\ue0b0", 'right': "\ue0b2"},
      \ 'subseparator': { 'left': "\ue0b1", 'right': "\ue0b3"}
\}
"}}}
" incsearch{{{
map / <Plug>(incsearch-forward)
map ? <Plug>(incsearch-backward)
map g/ <Plug>(incsearch-stay)
let g:incsearch#auto_nohlsearch = 1
map n  <Plug>(incsearch-nohl-n)
map N  <Plug>(incsearch-nohl-N)
map *  <Plug>(incsearch-nohl-*)
map #  <Plug>(incsearch-nohl-#)
map g* <Plug>(incsearch-nohl-g*)
map g# <Plug>(incsearch-nohl-g#)
"}}}
" vim-marching"{{{
" use with NeoComplete
let g:marching_enable_neocomplete = 1

if !exists('g:neocomplete#force_omni_input_patterns')
  let g:neocomplete#force_omni_input_patterns = {}
endif

let g:neocomplete#force_omni_input_patterns.cpp =
\		'[^.[:digit:] *\t]\%(\.\|->\)\w*\|\h\w*::\w*'
"}}}
" Vinarise{{{
let g:vinarise_enable_auto_detect = 1
"}}}
" Gist.vim{{{
let g:gist_detect_filetype = 1

"}}}

" マシン固有の設定 (リポジトリ管理外)
if filereadable(expand('~/.vimrc.local'))
  source ~/.vimrc.local
endif

" vim:set ts=4 sw=4 ft=vim fenc=utf-8 foldmethod=marker :
