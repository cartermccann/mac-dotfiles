# POSIX login shells (sh -lc, used by T3 Code over SSH)
eval "$(/opt/homebrew/bin/brew shellenv)"
export PATH="$HOME/.local/bin:$HOME/dotfiles/bin:$HOME/.cargo/bin:$PATH"
