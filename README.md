# .dotfiles
Config and dotfiles made to be used with GNU stow

## Installing dependencies with yay:
```bash
yay -S --needed - < dependencies
```

## Applying configurations
```bash
stow --dotfiles --target=/home/$USER/ [packages]
```

## Configured programs:
- fish
- nvim
- kitty
- clipse
- git
- hyprland
- waybar
- ipython
- sddm (system config, not stowed: `sudo install -Dm644 sddm/theme.conf /etc/sddm.conf.d/theme.conf`)

