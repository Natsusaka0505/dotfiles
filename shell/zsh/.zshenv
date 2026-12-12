# ~/.zshenv (symlink → dotfiles/shell/zsh/.zshenv)
# 最早被讀取的 zsh 設定檔。指定 ZDOTDIR 讓之後的 .zshrc / .zprofile / aliases.zsh
# 從 dotfiles repo 被讀取。

export ZDOTDIR="$HOME/dotfiles/shell/zsh"

# Unity CLI（沒安裝時略過）
if [[ -f "$HOME/.unity/env" ]]; then
  . "$HOME/.unity/env"
fi
