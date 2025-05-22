# TODO

- image border plugin
- trumpet notifications (can pull guy out to fall into abyss)
+ rofi theme
- push dotfiles to git repo

# Deps

- a cpu, gpu, motherboard, monitor, keyboard, probably a network adapter of some sort, etc.
- the LATEST version of hyprland-git
- hyprpolkitagent
- wireplumber, pipewire, pipewire-jack, pipewire-alsa, pipewire-pulse
- xdg-desktop-portal-hyprland, xdg-desktop-portal-gtk
- zsh
- quickshell
- upower
- kitty
- ttf-bigblueterminal-nerd
- rofi
- brightnessctl
- sox
- nvim
- hyprshot
- hyprpicker
- zig 0.14.0, vulkan-devel (optional: to run minecraftty)

## Plugins

Install and enable my plugins (see below).

```
hyprpm udpate

hyprpm add https://codeberg.org/zacoons/ipc-closewindowv2
hyprpm add https://codeberg.org/zacoons/imgborders

hyprpm enable ipc-closewindowv2
hyprpm enable imgborders
```

# Setup

Clone the dotfiles and launch Hyprland. Unless your name is also zac, you'll probably need to go through all the config files and change `/home/zac/thing` to `/home/yourhome/thing`.

