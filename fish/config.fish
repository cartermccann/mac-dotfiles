# Ported from nix-config home/shell.nix (programs.fish)
if test -x /opt/homebrew/bin/brew
    /opt/homebrew/bin/brew shellenv | source
end
fish_add_path -g $HOME/.local/bin $HOME/dotfiles/bin $HOME/.cargo/bin
set -gx EDITOR nvim
set -gx VISUAL nvim
set -gx GOPATH $HOME/.local/share/go
set -gx GOBIN $HOME/.local/bin

status is-interactive; or return

# Aliases
alias ..='cd ..'
alias ...='cd ../..'
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline --graph'
alias gd='git diff'
alias gb='git branch'
alias dc='docker-compose'
alias dps='docker ps'
alias dimg='docker images'
alias dlog='docker logs'
alias ls='eza --icons'
alias cat='bat --paging=never'
alias grep='rg'
alias y='yazi'
alias vi=nvim
alias vim=nvim
alias tailscale=/Applications/Tailscale.app/Contents/MacOS/Tailscale
alias brewup='brew update; and brew bundle --file=~/dotfiles/Brewfile; and brew upgrade; and brew cleanup'

set -U fish_color_autosuggestion 90909a

function fish_greeting
    if not set -q TMUX; and command -q figlet
        comcreate-banner
    end
end

# tmux dev layout
function dev
    tmux new-session -d -s dev -c (pwd)
    tmux split-window -h -p 40 -c (pwd)
    tmux split-window -v -p 50 -c (pwd)
    tmux send-keys -t dev:1.1 nvim Enter
    tmux select-pane -t dev:1.1
    tmux attach -t dev
end

# One canonical tmux session
function t
    tmux attach; or tmux new -s work
end

# Git worktrees as `repo--branch` sibling dirs
function gwa --description "git worktree add -b <branch> ../<repo>--<branch>"
    if test (count $argv) -ne 1
        echo "usage: gwa <branch>"; return 1
    end
    set -l repo (basename (git rev-parse --show-toplevel)); or return 1
    set -l dir ../$repo--$argv[1]
    git worktree add -b $argv[1] $dir; and cd $dir
end

function gwr --description "remove current worktree dir + its branch"
    set -l dir (basename $PWD)
    set -l branch (string split --max 1 -- '--' $dir)[2]
    if test -z "$branch"
        echo "gwr: '$dir' is not a repo--branch worktree dir"; return 1
    end
    gum confirm "Remove worktree $dir and delete branch $branch?"; or return 1
    cd ..
    git -C (string replace -- "--$branch" "" $dir) worktree remove $dir --force
    and git -C (string replace -- "--$branch" "" $dir) branch -D $branch
end

# Tool integrations
# Nerd Font icons only where the font is known to have them (Ghostty, or NERD_FONT=1)
if test "$TERM_PROGRAM" != ghostty -a "$TERM_PROGRAM" != Apple_Terminal -a "$TERM" != xterm-ghostty -a "$NERD_FONT" != 1
    set -gx STARSHIP_CONFIG $HOME/dotfiles/starship-plain.toml
end
command -q starship; and starship init fish | source
command -q fzf; and fzf --fish | source
command -q zoxide; and zoxide init fish | source
command -q direnv; and direnv hook fish | source
command -q atuin; and atuin init fish | source
command -q wt; and wt config shell init fish 2>/dev/null | source
