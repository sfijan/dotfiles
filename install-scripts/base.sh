#!/usr/bin/env bash
# Base setup for a fresh Arch Linux install: yay, dotfiles (stow), desktop
# (Hyprland) and CLI packages, fish, tmux, nvim plugins, bluetooth.
#
# Run as your normal user (not root) from anywhere:
#   ~/src/dotfiles/install-scripts/base.sh
# The repo is expected at ~/src/dotfiles (tmux.conf hardcodes that path).
set -euo pipefail

if [[ $EUID -eq 0 ]]; then
    echo "Run this as your normal user, not root (sudo is used where needed)." >&2
    exit 1
fi

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$DOTFILES"

if [[ "$DOTFILES" != "$HOME/src/dotfiles" ]]; then
    echo "Warning: repo is at $DOTFILES, but tmux.conf expects ~/src/dotfiles." >&2
fi

# Git without the user's global config: git/config rewrites https://github.com/
# to SSH, which fails on a fresh machine without a GitHub SSH key.
git_https() { GIT_CONFIG_GLOBAL=/dev/null git "$@"; }

# --- bootstrap ---------------------------------------------------------------
sudo pacman -Syu --needed --noconfirm git base-devel stow openssh

if ! command -v yay &>/dev/null; then
    tmp="$(mktemp -d)"
    git_https clone https://aur.archlinux.org/yay.git "$tmp/yay"
    (cd "$tmp/yay" && makepkg -si --noconfirm)
    rm -rf "$tmp"
fi

# --- packages ----------------------------------------------------------------
packages=(
    # desktop
    hyprland hyprlock hypridle hyprshot hyprpolkitagent
    xdg-desktop-portal-hyprland uwsm waybar rofi nwg-displays
    wl-clipboard clipse brightnessctl power-profiles-daemon
    # audio
    pipewire pipewire-pulse wireplumber pavucontrol
    # fonts / theme
    adobe-source-code-pro-fonts ttf-jetbrains-mono-nerd noto-fonts adwaita-cursors
    # terminal / shell
    kitty fish fisher tmux yazi eza fzf ripgrep fd skim btop
    # editor (+ what lazy.nvim / mason / treesitter need)
    neovim unzip wget curl nodejs npm
    # misc
    ipython rsync downgrade
    # bluetooth
    bluez bluez-utils
    # login manager
    sddm sddm-astronaut-theme qt6-svg qt6-virtualkeyboard qt6-multimedia-ffmpeg
)
yay -S --needed --noconfirm "${packages[@]}"

# --- dotfiles ----------------------------------------------------------------
# Back up real (non-stow) config dirs that would conflict with stow.
backup_suffix=".bak-$(date +%Y%m%d%H%M%S)"
backup() {
    if [[ -e "$1" && ! -L "$1" ]]; then
        echo "Backing up $1 -> $1$backup_suffix"
        mv "$1" "$1$backup_suffix"
    fi
}
for dir in fish git hypr kitty nvim tmux waybar; do
    backup "$HOME/.config/$dir"
done
# These dirs also hold runtime data (clipboard history, logs, ipython history),
# so they stay real dirs and only the config file inside is linked.
backup "$HOME/.config/clipse/config.json"
backup "$HOME/.ipython/profile_default/ipython_config.py"

# Create parents so stow links the individual app dirs/files instead of
# folding ~/.config, ~/.config/clipse or ~/.ipython into the repo.
mkdir -p "$HOME/.config" "$HOME/.config/clipse" "$HOME/.ipython/profile_default"
stow --restow --dotfiles --ignore='\.claude' --target="$HOME" \
    fish git hyprland kitty nvim tmux waybar clipse ipython

# --- sddm --------------------------------------------------------------------
# System config, so it's copied (not stowed); the sddm user can't read ~.
sudo install -Dm644 "$DOTFILES/sddm/theme.conf" /etc/sddm.conf.d/theme.conf

# --- fish --------------------------------------------------------------------
if [[ "$(getent passwd "$USER" | cut -d: -f7)" != /usr/bin/fish ]]; then
    chsh --shell /usr/bin/fish
fi
# Installs the plugins listed in fish_plugins (fisher is a fish function).
fish -c 'fisher update'

mkdir -p "$HOME/bin"
ln -sfn "$DOTFILES/scripts/tmux-session-dispensary.sh" "$HOME/bin/tsd"

# --- tmux --------------------------------------------------------------------
if [[ ! -d "$HOME/.tmux/plugins/tpm" ]]; then
    git_https clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
fi
GIT_CONFIG_GLOBAL=/dev/null "$HOME/.tmux/plugins/tpm/bin/install_plugins"

# --- nvim --------------------------------------------------------------------
# Install lazy.nvim and plugins at the versions pinned in lazy-lock.json
# (restore, not sync, so the tracked lockfile isn't rewritten).
# mason installs LSPs on the first real start.
GIT_CONFIG_GLOBAL=/dev/null nvim --headless "+Lazy! restore" +qa

# --- services ----------------------------------------------------------------
sudo systemctl enable --now bluetooth.service power-profiles-daemon.service
# Enable only: starting it now would take over the screen mid-install.
sudo systemctl enable sddm.service

echo
echo "Done. Log out and back in for the shell change to take effect."
echo "Add an SSH key to GitHub before using gh:/GitHub remotes (git config uses SSH)."

# bluetoothctl
# power on
# agent on
# default-agent
# scan on
# trust <address>
# pair <address>
# connect <address>
