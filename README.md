# mac-dotfiles

macOS config for an always-on Mac Studio dev server on a Tailscale tailnet. Ported from my NixOS flake ([nix-config](https://github.com/cartermccann/nix-config)): same shell, prompt, tmux, git, Ghostty and Neovim setup, via Homebrew instead of Nix.

```sh
git clone https://github.com/cartermccann/mac-dotfiles ~/dotfiles
~/dotfiles/install.sh   # brew bundle, symlinks, ssh keys, services — safe to re-run
```

| Path | What |
|------|------|
| `Brewfile` | CLI tools, LSPs/formatters (no Mason), agents, OrbStack, Ghostty |
| `fish/`, `zsh/`, `profile` | fish is primary; zsh hands interactive sessions to fish |
| `starship.toml` / `starship-plain.toml` | Auseklis prompt; plain variant when the terminal lacks a Nerd Font (`NERD_FONT=1` forces icons) |
| `nvim/`, `auseklis/` | Neovim config + palette, from nix-config |
| `tmux/`, `git/`, `ghostty/`, `ssh/` | ported configs; `ssh/config` has tailnet host aliases |
| `cliproxyapi/` | CLIProxyAPI hub as a LaunchAgent on 127.0.0.1:8317 (secrets live in `~/.config/credentials`, never here) |
| `bin/server-check` | health check: auto-login, sleep, ssh, tailscale, T3 Code, docker |

One-time admin setup (needs sudo, not in this repo): auto-login, no auto macOS installs, restart after power loss/freeze.
