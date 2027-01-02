<div align="center">

# My Hyprland QS config

**moving wallpaper** · a few panels · one cat

</div>

<img src="screenshots/wave.gif" width="100%" alt="wallpaper">

| Guitar | Ribbons |
|---|---|
| ![](screenshots/guitar.gif) | ![](screenshots/ribbons.gif) |
| **Circle** | **Bars** |
| ![](screenshots/circle.jpg) | ![](screenshots/bars.jpg) |

| Side panel | System |
|---|---|
| ![](screenshots/sidepanel.png) | ![](screenshots/sysmon.png) |

| Calendar | Clipboard |
|---|---|
| ![](screenshots/calendar.png) | ![](screenshots/clipboard.png) |

| Player on the wallpaper | Moving widgets with the mouse |
|---|---|
| ![](screenshots/desktop.jpg) | ![](screenshots/deskedit.jpg) |

Ten clocks:

<img src="screenshots/clocks.gif" width="100%" alt="clock styles">

One track, eight players:

<img src="screenshots/players.gif" width="100%" alt="player styles">

Same mouse, same wallpaper, four of the nine ways the layers can move:

<img src="screenshots/spread.gif" width="100%" alt="spread styles">

<img src="screenshots/pet.gif" width="100%" alt="the cat">

Only the mountains are included, the other wallpapers here are just for show.

I started on KDE, then moved to Hyprland, then a friend showed me Quickshell and it got out of hand. This is what I use every day.

> **Work in progress.** This is not a finished product. It's my daily config, some things are missing or rough, and it will keep growing and changing over time. What changed: [CHANGELOG](CHANGELOG.md).

## What's inside

| folder | what it does |
|---|---|
| `wallpaper_parallax` | layered wallpaper that follows the cursor, with a clock, music player, synced lyrics and a cava visualizer |
| `sidepanel` | quick settings, sliders, player and an app launcher |
| `sysmon` | who is eating your cpu, gpu and battery |
| `calendar` | month view, Ukrainian holidays, moon phase |
| `clipboard` | clipboard history with pictures, search and pins |
| `pet` | a cat that walks on your windows. Can talk through a local Ollama model |
| `deskedit` | move, resize, copy and add wallpaper widgets with the mouse |
| `jsonedit` | small editor for all the json configs here |
| [`parallax_generator`](parallax_generator/README.md) | python script, cuts any picture into layers for the wallpaper |

Every module runs on its own, take only what you like. Only `deskedit` needs `wallpaper_parallax`.

## Dependencies

Package names are for Arch. `./install.sh --check` shows what you are missing, `./packages.sh` installs it:

```sh
./packages.sh                     # what all modules need
./packages.sh --all               # plus the nice to have ones
./packages.sh calendar sysmon     # only for these modules
./packages.sh --list              # just print the names
```

**For everything:** `hyprland` `quickshell` `ttf-jetbrains-mono-nerd`

| module | needs | nice to have |
|---|---|---|
| `wallpaper_parallax` | `cava` | `gsfonts` (clock font), `qt6-multimedia` (video widgets), `mpv` (sound in the example widget) |
| `sidepanel` | `wireplumber` `networkmanager` `brightnessctl` `power-profiles-daemon` `wofi` `util-linux` | `bluez-utils` `blueman` `nm-connection-editor` `pavucontrol` `swaync` `hyprshot` `xdg-user-dirs` `qt6-imageformats` (webp avatar) |
| `sysmon` | `bash` `gawk` `util-linux` | `nvidia-utils` (NVIDIA only), `kitty` and `htop` (the button) |
| `calendar` | nothing | |
| `clipboard` | `cliphist` `wl-clipboard` `file` | `wl-clip-persist` (copied text survives when you close the app) |
| `pet` | nothing | `ollama` (brain), `grim` (lets it see the screen), `pipewire-audio` (sounds), `libnotify` (timer) |
| `deskedit` | `wallpaper_parallax` | `qt6-multimedia` (video widgets) |
| `jsonedit` | nothing | |
| `parallax_generator` | `python` `python-onnxruntime-cpu` `python-opencv` `python-numpy` `python-scipy` | or use a venv, see its [README](parallax_generator/README.md) |

The right click menu of the pet and its `commands` also mention `kitty`, `htop`, `dolphin` and `zed`. Change them to what you use.

## Install

I don't recommend installing it automatically. Do it yourself: take one folder, run it, open its json and change things. You will understand how it works, and it will be your config, not a copy of mine.

```sh
git clone https://github.com/ZaZe0/my-hyprland-qs-config.git
mkdir -p ~/.config/quickshell
cp -r my-hyprland-qs-config/calendar ~/.config/quickshell/
qs -p ~/.config/quickshell/calendar/shell.qml
```

Then the next one. If you already have a folder with the same name, back it up first.

<details>
<summary>I'm lazy, give me the script</summary>

```sh
cd my-hyprland-qs-config
./install.sh                    # everything
./install.sh calendar sysmon    # only these
```

It asks first, moves your old folders to `~/.config/quickshell-backup-<date>` and copies the new ones. It doesn't install packages (that's `packages.sh`) and doesn't touch your Hyprland config.

</details>

Autostart in `hyprland.conf`:

```ini
exec-once = qs -p ~/.config/quickshell/wallpaper_parallax/shell.qml
exec-once = qs -p ~/.config/quickshell/sidepanel/shell.qml
exec-once = qs -p ~/.config/quickshell/sysmon/shell.qml
exec-once = ~/.config/quickshell/sysmon/sysmon-history.sh
exec-once = qs -p ~/.config/quickshell/calendar/shell.qml
exec-once = qs -p ~/.config/quickshell/pet/shell.qml

# clipboard history
exec-once = qs -p ~/.config/quickshell/clipboard/shell.qml
exec-once = wl-paste --type text --watch cliphist store
exec-once = wl-paste --type image --watch cliphist store
```

Or in `hyprland.lua`, if you already have a `hyprland.start` block, put the lines inside it:

```lua
hl.on("hyprland.start", function()
  hl.exec_cmd("qs -p ~/.config/quickshell/wallpaper_parallax/shell.qml")
  hl.exec_cmd("qs -p ~/.config/quickshell/sidepanel/shell.qml")
  hl.exec_cmd("qs -p ~/.config/quickshell/sysmon/shell.qml")
  hl.exec_cmd("~/.config/quickshell/sysmon/sysmon-history.sh")
  hl.exec_cmd("qs -p ~/.config/quickshell/calendar/shell.qml")
  hl.exec_cmd("qs -p ~/.config/quickshell/pet/shell.qml")

  -- clipboard history
  hl.exec_cmd("qs -p ~/.config/quickshell/clipboard/shell.qml")
  hl.exec_cmd("wl-paste --type text --watch cliphist store")
  hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)
```

Open a panel (works for `sidepanel`, `sysmon`, `calendar`, `clipboard` and `pet`):

```sh
qs -p ~/.config/quickshell/sidepanel/shell.qml ipc call sidepanel toggle
```

## Settings

Each module has a json file with comments. Save it and it reloads.

- **[Guide](GUIDE.md)**: keybinds, your own wallpapers and tiles, how to throw the cat
- **[Config reference](docs/config.md)**: every json, other screens, colors
- **[Moving widgets with the mouse](docs/deskedit.md)**
- **[JSON editor](docs/jsonedit.md)**
- **[Clipboard](docs/clipboard.md)**

Want another language? Most of the calendar and sysmon texts are in the json, the rest is in the qml.

The pet's brain is on by default and only talks to Ollama on your own machine. Turn it off with `"brain": { "enabled": false }`.

## Thanks

- [Quickshell](https://quickshell.org), none of this exists without it
- [Hyprland](https://hyprland.org)
- [Arch Linux](https://archlinux.org), come on, he's the boss here. We all just live in his `pacman -Syu`
- [cava](https://github.com/karlstav/cava) for the visualizer data
- [LRCLIB](https://lrclib.net) for free synced lyrics
- [cliphist](https://github.com/sentriz/cliphist) for the clipboard history
- [Ollama](https://ollama.com) for the cat's brain
- [Nerd Fonts](https://www.nerdfonts.com) for the icons
- [Depth Anything V2](https://github.com/DepthAnything/Depth-Anything-V2) for the depth in `parallax_generator`
- the friend who told me to try Quickshell

### About AI

I started this config by hand, that's how I learned Quickshell. Neural networks joined around the music player, because that one was really hard to do alone. Since then they help me with code, and the ideas, the look and the final word are mine.

So thanks to them too:

- [Claude](https://claude.ai)
- [ChatGPT](https://chatgpt.com)
- [Gemini](https://gemini.google.com)
- [DeepSeek](https://www.deepseek.com). Oh my god, the king is here too. Everybody stand up, and nobody ask about the secret API

The wallpapers, the gif and the sound in `wallpaper_parallax/assets` belong to their authors. If something is yours, open an issue and I'll add your name or remove it.

## License

GPL-3.0-or-later, see [LICENSE](LICENSE).

<sub>by ZaZe0_NotO</sub>
