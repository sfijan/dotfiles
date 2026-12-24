#!/usr/bin/env bash
# Development tools. Run after base.sh, as your normal user.
set -euo pipefail

if [[ $EUID -eq 0 ]]; then
    echo "Run this as your normal user, not root (sudo is used where needed)." >&2
    exit 1
fi

if ! command -v yay &>/dev/null; then
    echo "yay not found, run base.sh first." >&2
    exit 1
fi

yay -S --needed --noconfirm tldr clang go gopls stylua python-pynvim

# docker
yay -S --needed --noconfirm docker docker-compose docker-buildx
sudo usermod --append --groups docker "$USER"
sudo systemctl enable --now docker.service

echo
echo "Done. Log out and back in for the docker group to take effect."
