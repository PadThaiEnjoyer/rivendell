# TODO

+ nice bg
+ paper sound on open/close
+ easing for background parallax
+ fastfetch
- image border plugin
- trumpet notifications (can pull guy out to fall into abyss)
- status bar
+ rofi theme
- fancy looking screenshot tool
- push dotfiles to git repo
- discord theme?

# Deps

- a cpu, gpu, motherboard, monitor, keyboard, probably a network adapter of some sort, etc.
- GNU coreutils, etc.
- hyprland
- hyprpolkitagent
- wireplumber, pipewire, pipewire-jack, pipewire-alsa, pipewire-pulse
- xdg-desktop-portal-hyprland, xdg-desktop-portal-gtk
- zsh
- hyprshot
- hyprpicker
- quickshell
- upower
- kitty
- rofi
- brightnessctl
- sox
- nvim
- zig 0.14.0, vulkan-devel (optional: to run minecraftty)

## Plugins

Install the official plugins and enable hyprwinwrap. Also install and enable my plugins (see below).

```
hyprpm udpate

hyprpm add https://github.com/hyprwm/hyprland-plugins
hyprpm add https://codeberg.org/zacoons/ipc-closewindowv2
hyprpm add https://codeberg.org/zacoons/imgborders

hyprpm enable hyprwinwrap
hyprpm enable ipc-closewindowv2
hyprpm enable imgborders
```

