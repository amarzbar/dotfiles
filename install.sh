#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

for d in fastfetch ghostty i3 kitty neofetch nvim picom polybar rofi tmux; do
    ln -sfn "$DOTFILES/$d" "$HOME/.config/$d"
done

# zsh: Oh My Zsh with the roundy prompt theme
ln -sfn "$DOTFILES/zsh/zshrc" "$HOME/.zshrc"
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi
ROUNDY="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/roundy"
if [ ! -d "$ROUNDY" ]; then
    git clone --depth 1 https://github.com/nullxception/roundy.git "$ROUNDY"
fi
touch "$HOME/.zshrc.local"
