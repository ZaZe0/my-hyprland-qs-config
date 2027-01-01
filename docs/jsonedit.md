# JSON editor

`jsonedit` opens all the configs here as normal settings, with switches and sliders. Comments in the files stay where they were.

![jsonedit](../screenshots/jsonedit.jpg)

## Open it

```sh
qs -p ~/.config/quickshell/jsonedit/shell.qml
```

It opens the last file. To open a certain one:

```sh
JSONEDIT_FILE=~/.config/quickshell/pet/pet.json qs -p ~/.config/quickshell/jsonedit/shell.qml
```

Nice as a keybind:

```ini
bind = SUPER CTRL, J, exec, qs -p ~/.config/quickshell/jsonedit/shell.qml
```

```lua
hl.bind("SUPER + CTRL + J", hl.dsp.exec_cmd("qs -p ~/.config/quickshell/jsonedit/shell.qml"))
```

## How it works

1. Modules are on the left. Click one, its sections open under it.
2. Change something. It is saved right away and the module reloads, so you see the result while you edit.
3. Changed rows get a peach line on the left. `↺` brings back the value from before you opened the file.

Want to save by hand? Turn off `Save right away` at the bottom, a `Save` button appears.

| key | what |
|---|---|
| `Ctrl+F` | search by name or comment |
| `Ctrl+Z` | undo |
| `Ctrl+Shift+Z` or `Ctrl+Y` | redo |
| `Ctrl+S` | save now |
| `Ctrl+O` | open any other json |
| `Esc` | clear the search |

## What you will see

| in the file | in the editor |
|---|---|
| `true` / `false` | switch |
| number | `−` and `+`, hold to go faster |
| `opacity`, `alpha` from 0 to 1 | slider |
| `"#f2b48c"` | color, click the square to pick |
| text with options in the comment | buttons or a list |
| list of short words | chips, `‹` `›` move, `✕` removes |
| list of long lines | text field, one line is one item |

The switch in the title of a group is its `enabled`.

`Show … more` at the bottom of a section shows options that exist in the code but not in your file. Change one and it gets written.

## Your own module

Put it next to the others as `~/.config/quickshell/<name>/<anything>.json` and restart the editor, it will be in the list.

Comments do the work:

```json
{
  "side": "left",     // left / right
  "mode": "fast",     // "fast", "slow", "off"
  "width": 300        // px
}
```

`a / b / c` or `"a", "b"` in a comment becomes a choice. Any other comment is shown as a hint.

## What it can't do

- Only json, no `hyprland.conf`, css or qml.
- It doesn't add new keys with any name you like. Use `{ }` at the top to open the file as text. The program for that is `editor` in `jsonedit/config.json`.
- Files over 200 KB and deeper folders are not in the list. Open them with `Ctrl+O`.

## Its own settings

`jsonedit/config.json`:

| key | what |
|---|---|
| `startFile` | always open this file, `""` = the last one |
| `autosave` | the switch at the bottom |
| `backup`, `backupDir` | copy before the first change, `""` = next to the file, as `.bak` |
| `scanQml` | look for options in the code |
| `editor` | program for the `{ }` button |
| `hide` | file names to skip |
| `maxWidth`, `fontSize`, `radius`, `opacity`, colors | looks |

## Problems

| problem | try |
|---|---|
| "Error in the file", with a line number | fix that line in a text editor, it reloads by itself |
| changed something, nothing happened | is the module running? |
| a new module is not in the list | restart the editor |
