set re=1 " syntax highlightが重くならないための設定 (TODO: 外して重さを計測する)
" 検索 {{{
set incsearch
set hlsearch
" }}}
" ファイル処理  {{{
set encoding=utf-8
set fileencodings=ucs-bom,utf-8,iso-2022-jp,cp932,euc-jp,default,latin1
setglobal fileencoding=utf-8 " set だと非 modifiable なバッファで再読み込み時に E21
" set backupdir=$HOME/.vim/backup
set nobackup
set directory=$HOME/.vim/swp
" swp ディレクトリが無いとスワップを作れず E303 になるので作っておく
if !isdirectory(expand('~/.vim/swp'))
  call mkdir(expand('~/.vim/swp'), 'p')
endif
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
  Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
  Plug 'junegunn/fzf.vim'
  Plug 'tomasr/molokai'
  Plug 'mattn/vim-gist'
  Plug 'mattn/webapi-vim'
  Plug 'tpope/vim-endwise'
  Plug 'tomtom/tcomment_vim'
  Plug 'lambdalisue/vim-suda'
  " 補完・LSP
  Plug 'prabirshrestha/vim-lsp'
  Plug 'mattn/vim-lsp-settings'
  Plug 'prabirshrestha/asyncomplete.vim'
  Plug 'prabirshrestha/asyncomplete-lsp.vim'
  Plug 'prabirshrestha/asyncomplete-buffer.vim'
  Plug 'prabirshrestha/asyncomplete-neosnippet.vim'
  Plug 'Shougo/neosnippet.vim'
  Plug 'Shougo/neosnippet-snippets'
  Plug 'osyo-manga/vim-stargate'
  "Plug '2GMon/mikutter_mode.vim'
  Plug 'zwpp/mikutter_mode.vim'
  Plug 'thinca/vim-quickrun'
  Plug 'itchyny/lightline.vim'
  Plug 'haya14busa/is.vim'
  Plug 'vim-ruby/vim-ruby'
  Plug 'vim-jp/vimdoc-ja'
  Plug 'dart-lang/dart-vim-plugin'
  Plug 'shiracamus/vim-syntax-x86-objdump-d'
  Plug 'fidian/hexmode'
  Plug 'Shougo/vinarise.vim' " ビットマップ表示用 (要 +python3)
  Plug 'tpope/vim-surround'
  Plug 'kana/vim-textobj-user'
  Plug 'kana/vim-textobj-line'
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
" LSP (vim-lsp + vim-lsp-settings){{{
" サーバーは :LspInstallServer で入れる (PATH 上にあればそれを使う)
let g:lsp_diagnostics_echo_cursor = 1
function! s:on_lsp_buffer_enabled() abort
  setlocal omnifunc=lsp#complete
  if exists('+tagfunc')
    setlocal tagfunc=lsp#tagfunc
  endif
  nmap <buffer> gd   <Plug>(lsp-definition)
  nmap <buffer> gr   <Plug>(lsp-references)
  nmap <buffer> K    <Plug>(lsp-hover)
  nmap <buffer> <F2> <Plug>(lsp-rename)
  nmap <buffer> [g   <Plug>(lsp-previous-diagnostic)
  nmap <buffer> ]g   <Plug>(lsp-next-diagnostic)
endfunction
augroup vimrc_lsp
  autocmd!
  autocmd User lsp_buffer_enabled call s:on_lsp_buffer_enabled()
augroup END
"}}}
" 補完 (asyncomplete){{{
let g:asyncomplete_min_chars = 2
augroup vimrc_asyncomplete
  autocmd!
  autocmd User asyncomplete_setup call asyncomplete#register_source(
  \ asyncomplete#sources#buffer#get_source_options({
  \   'name': 'buffer',
  \   'allowlist': ['*'],
  \   'completor': function('asyncomplete#sources#buffer#completor'),
  \ }))
  autocmd User asyncomplete_setup call asyncomplete#register_source(
  \ asyncomplete#sources#neosnippet#get_source_options({
  \   'name': 'neosnippet',
  \   'allowlist': ['*'],
  \   'completor': function('asyncomplete#sources#neosnippet#completor'),
  \ }))
augroup END
" Plugin keymap"{{{
inoremap <expr><S-TAB> pumvisible() ? "\<C-p>" : "\<S-TAB>"
" neocomplete 時代と同じく、候補表示中の Space は確定のみ (空白は入らない)
inoremap <expr><Space> pumvisible() ? asyncomplete#close_popup() : "\<Space>"
"}}}

augroup vimrc_filetype
  autocmd!
  " 辞書は <C-x><C-k> で手動補完用
  autocmd FileType c setlocal dictionary=~/.vim/dict/c.dict
  autocmd FileType ruby setlocal dictionary=~/.vim/dict/ruby.dict
  autocmd FileType whitespace setlocal nolist nocursorline nocursorcolumn
augroup END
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
\   '*': {'runner': 'job'},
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
" 検索 (is.vim){{{
" 本体の incsearch を使い、カーソル移動で検索ハイライトを自動で消す
"}}}
" fzf{{{
" ctrlp と同じ <C-p> でファイル検索 (アウトラインは LSP の :LspDocumentSymbol)
nnoremap <C-p> :<C-u>Files<CR>
"}}}
" suda{{{
" 権限の無いファイルは開く/保存時に自動で sudo (旧 sudo.vim の sudo:% は suda://%)
let g:suda_smart_edit = 1
"}}}
" バイナリ編集 (hexmode + xxd, ビットマップ表示は vinarise){{{
" vim -b で開くか、以下の拡張子なら自動で xxd 表示。:Hexmode で切り替え
let g:hexmode_patterns = '*.bin,*.exe,*.dll,*.o,*.obj,*.so,*.a,*.dylib,*.out,*.elf,*.class'
let g:hexmode_xxd_options = '-g 1'
" 旧 :VinarisePluginDump の代わり: objdump -d の結果を dis シンタックスで開く
function! s:objdump(file) abort
  let l:file = fnamemodify(empty(a:file) ? expand('%') : a:file, ':p')
  new
  setlocal buftype=nofile bufhidden=wipe noswapfile
  execute 'silent read !objdump -d ' . shellescape(l:file)
  silent 1delete _
  setlocal filetype=dis nomodified
endfunction
command! -nargs=? -complete=file Objdump call s:objdump(<q-args>)
" ビットマップ表示だけ vinarise を使う (自動判定は hexmode に任せる)
" NUL / 制御文字 / ASCII / 0x80 以上を色分け。GUI 向け (端末では遅い)
let g:vinarise_enable_auto_detect = 0
function! s:bitmapview(file) abort
  if !has('python3')
    echohl ErrorMsg | echo 'BitmapView: +python3 の Vim が必要です' | echohl None
    return
  endif
  execute 'Vinarise' fnameescape(fnamemodify(empty(a:file) ? expand('%') : a:file, ':p'))
  VinarisePluginBitmapView
endfunction
command! -nargs=? -complete=file BitmapView call s:bitmapview(<q-args>)
"}}}
" Gist.vim{{{
let g:gist_detect_filetype = 1

"}}}

" マシン固有の設定 (リポジトリ管理外)
if filereadable(expand('~/.vimrc.local'))
  source ~/.vimrc.local
endif

" vim:set ts=4 sw=4 ft=vim fenc=utf-8 foldmethod=marker :
