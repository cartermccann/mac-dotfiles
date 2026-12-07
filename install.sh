#!/bin/bash
# Bootstrap this Mac from ~/dotfiles. Safe to re-run.
set -e
D="$HOME/dotfiles"
ts=$(date +%Y%m%d%H%M%S)

link() { # link <src> <dest>
  mkdir -p "$(dirname "$2")"
  if [ -e "$2" ] && [ ! -L "$2" ]; then mv "$2" "$2.bak-$ts"; echo "backed up $2"; fi
  ln -sfn "$1" "$2"; echo "linked $2"
}

echo "==> Homebrew packages"
brew bundle --file="$D/Brewfile"

echo "==> Config symlinks"
link "$D/zsh/zshrc"          "$HOME/.zshrc"
link "$D/zsh/zprofile"       "$HOME/.zprofile"
link "$D/profile"            "$HOME/.profile"
link "$D/fish/config.fish"   "$HOME/.config/fish/config.fish"
link "$D/starship.toml"     "$HOME/.config/starship.toml"
link "$D/tmux/tmux.conf"     "$HOME/.config/tmux/tmux.conf"
link "$D/git/gitconfig"      "$HOME/.config/git/config"
link "$D/ghostty"            "$HOME/.config/ghostty"
link "$D/nvim"               "$HOME/.config/nvim"
link "$D/auseklis"           "$HOME/.config/auseklis"
link "$D/ssh/config"         "$HOME/.ssh/config"

echo "==> Rust toolchain"
command -v rustc >/dev/null || rustup-init -y --no-modify-path >/dev/null 2>&1 || rustup default stable

echo "==> SSH"
mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
touch "$HOME/.ssh/authorized_keys"
grep -v '^#' "$D/ssh/authorized_keys" | while read -r k; do
  [ -n "$k" ] || continue
  if ! grep -qF "$(echo "$k" | awk '{print $2}')" "$HOME/.ssh/authorized_keys"; then echo "$k" >> "$HOME/.ssh/authorized_keys"; fi
done
chmod 600 "$HOME/.ssh/authorized_keys"
[ -f "$HOME/.ssh/id_ed25519" ] || ssh-keygen -t ed25519 -N "" -C "comcreate@carters-mac-studio" -f "$HOME/.ssh/id_ed25519"
echo "This Mac's public key (add to other machines / GitHub):"
cat "$HOME/.ssh/id_ed25519.pub"

echo "==> CLIProxyAPI (127.0.0.1:8317)"
mkdir -p "$HOME/.config/credentials" "$HOME/.cli-proxy-api"; chmod 700 "$HOME/.config/credentials" "$HOME/.cli-proxy-api"
[ -f "$HOME/.config/credentials/cliproxyapi.env" ] || ( umask 077; printf 'MANAGEMENT_PASSWORD=%s\nCLIPROXY_API_KEY=%s\n' "$(openssl rand -hex 24)" "$(openssl rand -hex 24)" > "$HOME/.config/credentials/cliproxyapi.env" )
sed "s|/Users/comcreate|$HOME|g" "$D/cliproxyapi/io.comcreate.cliproxyapi.plist" > "$HOME/Library/LaunchAgents/io.comcreate.cliproxyapi.plist"
launchctl bootout "gui/$(id -u)/io.comcreate.cliproxyapi" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$HOME/Library/LaunchAgents/io.comcreate.cliproxyapi.plist"

echo "==> Neovim plugins"
nvim --headless "+Lazy! restore" +qa 2>/dev/null || true
echo "Done. Open a new terminal."
