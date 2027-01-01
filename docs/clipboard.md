# Clipboard

History of everything you copied, with search, pictures and pins. It is a face for [cliphist](https://github.com/sentriz/cliphist).

<img src="../screenshots/clipboard.png" width="420" alt="clipboard">

## Setup

```sh
sudo pacman -S --needed cliphist wl-clipboard file
```

`hyprland.conf`:

```ini
exec-once = wl-paste --type text --watch cliphist store
exec-once = wl-paste --type image --watch cliphist store
exec-once = qs -p ~/.config/quickshell/clipboard/shell.qml

bind = SUPER CTRL, V, exec, qs -p ~/.config/quickshell/clipboard/shell.qml ipc call clipboard toggle
```

`hyprland.lua`:

```lua
hl.on("hyprland.start", function()
  hl.exec_cmd("wl-paste --type text --watch cliphist store")
  hl.exec_cmd("wl-paste --type image --watch cliphist store")
  hl.exec_cmd("qs -p ~/.config/quickshell/clipboard/shell.qml")
end)

hl.bind("SUPER + CTRL + V", hl.dsp.exec_cmd("qs -p ~/.config/quickshell/clipboard/shell.qml ipc call clipboard toggle"))
```

The two `wl-paste` lines collect the history, without them the panel is empty.

On Wayland copied text disappears when you close the app. `wl-clip-persist` fixes that:

```ini
exec-once = wl-clip-persist --clipboard regular
```

```lua
-- inside hyprland.start
hl.exec_cmd("wl-clip-persist --clipboard regular")
```

## Keys

| key | what |
|---|---|
| just type | search |
| `↑` `↓`, `PageUp` `PageDown` | choose |
| `Enter` or click | copy |
| `Ctrl+P` or right click | pin, unpin |
| `Delete` or middle click | delete |
| `Tab` | all, text, images, pinned |
| `Esc` or a click outside | close |

It only copies, paste with `Ctrl+V` as usual.

## Good to know

- `Clear` asks once more, then deletes the whole history. Pins stay.
- `Delete` doesn't touch pins, unpin them first.
- Search looks at the first 400 characters, see `items.previewChars`.

## Settings

`clipboard/settings.json`:

| key | what |
|---|---|
| `panel.position` | `center`, a corner, `cursor`, or `bottom` for a wide strip of cards |
| `panel.width`, `height`, `stripHeight` | size, the last one is for `bottom` |
| `items.maxLines`, `imageHeight` | how much of an item you see |
| `behavior.closeOnCopy` | `false` = stay open after copying |
| `behavior.startFilter` | `all`, `text`, `image`, `pin` |
| `behavior.showPinsFirst` | pins at the top |
| `labels` | every text, translate it if you want |

## Privacy

Everything you copy gets in, passwords too. Pins and previews are plain files in `clipboard/data`, don't share that folder. To delete one thing select it and press `Delete`.

## Problems

| problem | try |
|---|---|
| empty panel | `cliphist list`. Empty too? Start the `wl-paste` lines |
| text is there, pictures are not | you miss the `--type image` line |
| doesn't open | is it running? `pgrep -af clipboard/shell.qml` |
