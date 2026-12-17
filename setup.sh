#!/bin/bash
DOT_FILES=(.Xmodmap .vimrc .gvimrc .vim .zshrc .gitconfig .zsh)

for file in ${DOT_FILES[@]}
do
    ln -s $HOME/dotfiles/$file $HOME/$file
done
#install zplug

if command -v zsh >/dev/null ;then
  curl -sL --proto-redir -all,https https://raw.githubusercontent.com/zplug/installer/master/installer.zsh | zsh
fi

#vim: plugin は vim-plug で入れる (vimrc が plug.vim を取得する)
if command -v vim >/dev/null ;then
  mkdir -p $HOME/dotfiles/.vim/swp
  vim -N -es -u $HOME/.vimrc -i NONE -c 'PlugInstall --sync' -c 'qa'
fi

