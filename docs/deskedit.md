# Moving widgets with the mouse

`deskedit` edits the wallpaper right on the desktop: the clock, player, lyrics, visualizer, pictures, videos and the layers themselves.

![deskedit](../screenshots/deskedit.jpg)

## Open it

Click the `Widgets` tile in the side panel, or:

```sh
qs -n -p ~/.config/quickshell/deskedit/shell.qml
```

`-n` means a second copy won't start. The wallpaper has to be running, `deskedit` only talks to it.

If there are windows on your workspace, it moves you to an empty one and brings you back when you exit.

## First try

1. Click the frame of the clock. It turns peach, a card with settings opens on the side.
2. Drag it. It snaps to the center, the edges and other widgets. Hold `Shift` if you don't want that.
3. Drag the dot in the corner, the clock gets bigger.
4. Don't like it? `Ctrl+Z`.
5. Like it? `Ctrl+S`, then `Esc`.

Until you save, the file is not touched. Undo works until you save too.

## Keys

| key | what |
|---|---|
| arrows | move by 1 px |
| `Shift` + arrows | move by 10 px |
| `Shift` while dragging | no snapping |
| `Tab`, `Shift+Tab` | next, previous widget |
| `Ctrl+Z` | undo |
| `Ctrl+Y` or `Ctrl+Shift+Z` | redo |
| `Ctrl+S` | save |
| `Delete` | delete a picture, a video or a copy |
| `Esc` | exit, press twice to drop the changes |

## What the dot does

| widget | dot |
|---|---|
| clock | font size |
| player, lyrics | width and height |
| picture, video | size, proportions stay |
| visualizer | height, the dot is on top |
| visualizer `circle` | radius |

The visualizer takes the whole width, so it only moves up and down. `circle` moves anywhere.

## The card

All settings of the selected widget, in groups. Click a group to open it. Small text under a name is the comment from `settings.json`.

- `On` / `Off` hides the widget and keeps its settings.
- `Layer` decides what covers it. `on 1` sits on layer 1 and moves with it, `after 1` sits between layers 1 and 2. Click the word to switch.
- For colors click the square, or type a hex.
- `Left click`, `Right click` and `Middle click` of a picture are shell commands.

## Add a picture, gif or video

`+ Widget`, pick a file, drag it where you want. Videos need `qt6-multimedia`.

The folders at the top of the picker are `add.places` in `deskedit/settings.json`.

## The clock

`Style` switches between ten looks, the clock stays where it is. The dot changes the size. The card shows only the options that do something in this style.

## The player

`Style` changes the whole look, and the size with it. The center stays in place.

`Move parts` shows a frame around every part: cover, title, seek bar, time, buttons, volume. Drag a part to move it, drag the dot to scale it, arrows work too. Click `Move parts` again or press `Esc` when you are done. `Reset` puts everything back, only for this style.

If nothing plays, it shows a sample track, so you see what you are doing.

## Copies

`Copy` makes one more of the selected widget. Two clocks with different formats, lyrics on two sides, whatever. A copy lives its own life, changes in the original don't touch it.

Copies go to the `copies` list in the wallpaper's `settings.json`. Every visualizer is one more `cava` process, so don't go crazy.

The original clock, player, lyrics and visualizer can't be deleted, only turned off.

## Change the wallpaper

Click `Wallpaper` at the top.

- `↑` `↓` change the order, `✕` removes a layer. The list goes from far to near.
- Click a layer to change its picture, position, speed or depth.
- `+ Layer` adds one in front.
- `Another wallpaper…` takes one picture, or a whole folder of layers. Files are sorted by name, `layer2` goes before `layer10`.
- `⇅` flips the order if everything is inside out.
- `Motion style`, `Who goes where` and `Motion axis` change how the layers follow the mouse. While this card is open they really move, so you see what you pick. Every style is described in the [config reference](config.md#movement).

Fewer layers than before? Check the `Layer` of the clock and the rest, they may be too deep or too high now.

## Its own settings

`deskedit/settings.json`:

| key | what |
|---|---|
| `wallpaper` | folder of the wallpaper, change it if you renamed it |
| `behavior.emptyWorkspace` | `false` = stay on the current workspace |
| `behavior.closeOnSave` | exit right after saving |
| `behavior.snap`, `snapDistance` | snapping and how close it starts |
| `behavior.step`, `bigStep` | arrows |
| `behavior.backup`, `backupDir` | copy of the old file before the first save |
| `add.places`, `add.size`, `add.layer` | file picker and new widgets |
| `panel.toolbar` | `top` or `bottom` |
| `panel.dim` | how dark the wallpaper gets while you edit |

## Problems

| problem | try |
|---|---|
| "The wallpaper doesn't answer" | start the wallpaper, check `wallpaper` in the settings |
| a frame around nothing | the file is missing, look at `source` |
| "settings.json was changed by another program" | `Reload` at the top takes the new file and drops your changes |
| "can't write" | the file or its folder is read-only. Nothing is lost, fix it and save again |
| saved something terrible | the old file is in `~/.config/backups/deskedit_<date>` |
