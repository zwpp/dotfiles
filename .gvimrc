set ambiwidth=double
set lines=40
set columns=120
" guifont の書式は GUI ごとに異なる (MacVim: "名前:h13.5", GTK: "名前 13.5")
if has('gui_macvim')
  let &guifont = 'Liga HackGenNerd Console:h13.5'
elseif has('gui_gtk')
  let &guifont = 'Liga HackGenNerd Console 13.5'
endif
let &guifontwide = &guifont
au BufEnter * execute 'lcd ' fnameescape(expand('%:p:h'))
set visualbell t_vb=
"センタークリックペースト無効化
map <MiddleMouse> <Nop>
imap <MiddleMouse> <Nop>
map <2-MiddleMouse> <Nop>
imap <2-MiddleMouse> <Nop>
map <3-MiddleMouse> <Nop>
imap <3-MiddleMouse> <Nop>
map <4-MiddleMouse> <Nop>
imap <4-MiddleMouse> <Nop>
"スクロールバー消し
set guioptions-=r
set guioptions-=R
set guioptions-=l
set guioptions-=L
"メニューバー消し
set guioptions-=m
"ツールバー消し
set guioptions-=T

