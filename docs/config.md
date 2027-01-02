# Config reference

What is where, and how to do the usual things. Every option has a comment in its json, here is the big picture.

- [Rules for all files](#rules-for-all-files)
- [Another screen](#another-screen)
- [Another palette](#another-palette)
- [Wallpaper](#wallpaper)
- [Visualizer](#visualizer)
- [Player](#player)
- [Lyrics](#lyrics)
- [Side panel](#side-panel)
- [System panel](#system-panel)
- [Calendar](#calendar)
- [Pet](#pet)

The rest: [deskedit](deskedit.md), [jsonedit](jsonedit.md), [clipboard](clipboard.md).

## Rules for all files

- Save = reload. No restart.
- Comments and trailing commas are fine.
- Broke the json? Old settings stay, the reason is in `qs log -p <module>/shell.qml`.
- Deleted a key? The default from the code is used.
- Sizes are in px, times with `Ms` in milliseconds, `opacity` and `alpha` from 0 to 1.
- Colors are `"#f2b48c"`. With transparency the alpha goes first, `"#80f2b48c"`.
- `""` in a font means the system font.

**Paths.** `"~/Pictures/a.png"`, `"/full/path.png"`, or relative to the module, `"./assets/a.png"`.

**Borders** are the same in all panels:

| key | what |
|---|---|
| `width` | `0` = no border |
| `color`, `color2` | gradient, `""` in `color2` = one color |
| `angle` | `0` left to right, `90` top to bottom |
| `radius` | corners |
| `glow`, `glowColor`, `glowOpacity` | light inside, `0` = off |

## Another screen

The defaults are for 1920x1200. If yours is different, change these in `wallpaper_parallax/settings.json`, or just drag everything with [deskedit](deskedit.md).

| key | on 1920x1200 | what it should be |
|---|---|---|
| `clock.x` | 965 | half of the width |
| `lyrics.x`, `lyrics.y` | 965, 600 | center |
| `player.x`, `player.y` | 865, 850 | top left corner of the card |
| `visualizer.bars.offsetY` | -600 | minus half of the height, so it is in the middle |

For 1920x1080 that is `lyrics.y` 540, `player.y` 730 and `offsetY` -540. For 2560x1440: `x` 1280, `lyrics.y` 720, `player` 1180 and 1090, `offsetY` -720.

With scaling count in scaled pixels: 2560x1440 at 1.25 is 2048x1152.

## Another palette

Everything uses the same few colors, so replace them in every file:

| color | role |
|---|---|
| `#0f2236` | background |
| `#1b3550` | cards, tiles |
| `#f2b48c` | accent |
| `#5ec4d8` | second accent |
| `#f3ece6` | text |
| `#9fb3c4` | dim text |
| `#2a1a12` | text on the accent |

Peach to green, in one go:

```sh
cd ~/.config/quickshell
cp -r . ~/quickshell-before-colors
sed -i 's/#f2b48c/#a6da95/gi' */*.json
```

The clock, player, lyrics and the pet menu have their own colors.

## Wallpaper

`wallpaper_parallax/settings.json`

| section | what |
|---|---|
| `parallax` | layers and how they move |
| `visualizer` | sound bars |
| `clock` | clock |
| `player` | music card |
| `lyrics` | synced lyrics |
| `widgets` | your pictures, gifs, videos |
| `copies` | copies made in deskedit |
| `cursor` | hide the cursor over the wallpaper |

Every part has `enabled`. Off means it is not even loaded.

The code is in `wallpaper_parallax/wallpaper`, one folder per module: `clock` `player` `lyrics` `visualizer` `widgets` `cursor`. `Parallax.qml` next to them is the layers.

### Where things sit

Layers count from 0, and 0 is the farthest.

| key | what |
|---|---|
| `atLayer: 1` | on layer 1, moves with it, closer layers cover it |
| `afterLayer: 1` | between layers 1 and 2 |
| `followLayer: 3` | moves like layer 3, whatever it sits on |
| `zOffset: 0.1` | a bit above its neighbours |
| `parallax: false` | doesn't move |
| `anchor` | what `x` and `y` mean: `top-left` or `center` of the thing |
| `screens` | only on these monitors, `["DP-1"]`. No list = everywhere |

### Movement

| key | what |
|---|---|
| `strength` | how far the closest layer goes, `0` = still |
| `smoothMs` | bigger = lazier |
| `invert` | towards the cursor or away |
| `pollMs` | how often it looks at the cursor |
| `motion` | how the layers follow the mouse |
| `spread` | which layer goes which way |
| `axis` | `both`, or only `x` or `y` |

`motion`:

| style | what you see | its options |
|---|---|---|
| `smooth` | just follows | |
| `spring` | flies past and swings back | `bounce`, 0 = no swinging |
| `snake` | close layers go first, far ones catch up | `lag`, how late they are |
| `swirl` | curls around the place it goes to | `bounce`, more = longer |
| `push` | a kick when you move the mouse, then back to the center | |
| `edges` | calm in the middle of the screen, moves near the edges | `deadZone`, size of the calm part |
| `drift` | floats by itself, the mouse only helps | `drift`, how much is its own, `driftSec`, seconds per circle |

`spread`:

| scheme | what you see |
|---|---|
| `normal` | everything goes one way, close layers go further |
| `opposite` | far layers go against the close ones. `pivot` is the depth that stands still, `backForce` is how hard the far ones go |
| `reverse` | far layers go further than close ones |
| `alternate` | every other layer goes back |
| `fan` | the direction turns with depth, from with the mouse to against it |
| `side` | far layers go sideways |
| `spiral` | a full turn from close to far |
| `sandwich` | close and far go together, the middle goes back |
| `weave` | every other layer: left and right, up and down |

Any `motion` works with any `spread`:

```json
"motion": "spring",
"bounce": 0.8,
"spread": "opposite",
"pivot": 0.3
```

Easier way: open [deskedit](deskedit.md), click `Wallpaper` and try them all, the layers move while you choose.

Everything stops when the mouse stops. Only `drift` never rests, so it is the worst one for a battery.

A layer can also have `speed` (drifts by itself), `depth` (0 to 1), `x`, `y`, `scale` and `opacity`.

### Several monitors

Everything shows up on every monitor. To keep something on one, add `screens` to the module, the copy or the widget:

```json
"player": { "screens": ["DP-1"] }
```

Names are in `hyprctl monitors`. Each visualizer is a `cava` and each lyrics block asks the server, so this saves some work too. A video plays its sound only on the first screen.

### Clock

Ten styles, `clock.style`:

![clock styles](../screenshots/clocks.gif)

| style | what it is |
|---|---|
| `text` | plain line, any `format` you like |
| `stack` | hours above minutes |
| `flip` | flip cards |
| `digital` | segments, like an old alarm clock |
| `matrix` | dots |
| `analog` | hands, with `numbers` and `ticks` if you want |
| `ring` | a ring for hours, minutes and seconds |
| `wheel` | rolling numbers |
| `binary` | binary, one column per digit |
| `words` | "quarter to ten", or "nine forty five" with `"form": "exact"`. Only in English |

`font.size` sets the size of every style. `accent` is the second color. Each style has a block with its own options, the other blocks are ignored.

`format` is the Qt one and works only in `text`: `hh:mm`, `hh:mm:ss`, `dd.MM  hh:mm`, `dddd`. The rest have `seconds` and `hours24`.

For all styles there are `date` (a line above or below), `effect` (shadow or glow) and `background`:

```json
"style": "flip",
"date": { "show": true, "uppercase": true },
"effect": { "type": "glow", "color": "#5ec4d8", "alpha": 1 },
"background": { "alpha": 0.6 }
```

Without seconds the clock wakes up once a minute. `analog.smooth` redraws all the time, so skip it on a battery.

### Widgets

| key | what |
|---|---|
| `type`, `source` | `image` or `video`, and the file |
| `width`, `height` | set one, the other follows |
| `rotation`, `scale`, `mirror`, `radius`, `opacity` | looks |
| `onClick` | commands for `left`, `right`, `middle` |
| `hit` | `alpha` = click only on the visible part, `box` = anywhere |
| `loop`, `muted`, `volume`, `autoplay`, `controls` | videos |

### Hide the cursor

```json
"cursor": { "enabled": true, "mode": "idle", "hideAfterMs": 3000 }
```

`idle` hides it after a while, `instant` shows it only while it moves, `hidden` never shows it.

## Visualizer

Each style has its own block, colors and height always come from `bars`:

| style | block |
|---|---|
| `bars` | `bars` |
| `wave`, `ribbons` | `wave` |
| `blocks`, `dots`, `lollipop`, `circle`, `strings`, `guitar` | the same name |

The extras: `peaks` are little caps, `pulse` jumps on bass, `silence` hides it when nothing plays, `scroll` makes it run, `glow` is glow.

**Wave at the bottom of the screen:**

```json
"afterLayer": 7,
"style": "wave",
"bars": {
  "bidirectional": false,
  "offsetY": 80,
  "maxHeight": 400,
  "colorMode": "frequency"
}
```

`afterLayer` is the number of your closest layer, otherwise the hill in front covers the wave. `offsetY` is a bit more than `strength`, so parallax doesn't show a gap under it. Change these keys in your `bars`, don't replace the whole block.

**Two colors:** `"colorMode": "frequency"` goes from `colorLow` on the left to `colorHigh` on the right, `"height"` from `colorBottom` to `colorTop`.

**Too bright:** lower `glow.opacity` first, then `bars.opacity`.

**Too quiet:** raise `bars.gain`.

**Laptop gets hot:** turn off `glow`, `bars.count` 64, `cava.framerate` 30.

## Player

Eight styles, `player.style`:

![player styles](../screenshots/players.gif)

| style | size | what it is |
|---|---|---|
| `card` | 200x350 | cover on top, buttons below |
| `row` | 440x160 | cover on the left |
| `bar` | 640x76 | thin strip |
| `poster` | 280x380 | cover on the whole card |
| `vinyl` | 360x420 | a record slides out of the sleeve and spins |
| `circle` | 300x300 | round, the ring around it is the seek bar |
| `cassette` | 400x260 | the reels turn and the tape runs from one to the other |
| `minimal` | 420x140 | text and a line, no card |

Each style is made for its size, so change `width` and `height` together with `style`. [deskedit](deskedit.md) does it for you. Other sizes work too, everything stretches.

| block | what |
|---|---|
| `progress` | seek bar: `line`, `wave` or `segments` |
| `place` | your own places for the parts, see below |
| `disc` | color and speed of the record and the reels |
| `stack` | several players at once: direction, limit, `ignore` |
| `show` | hide what you don't need, `extra` adds shuffle and repeat |
| `colors`, `sizes`, `text` | looks |
| `collapse` | small version of the card |
| `volume` | slider and mouse wheel |
| `animation` | all the movement, `enabled: false` = none |

**Move the parts.** Every style remembers its own places. The easy way is `Move parts` in [deskedit](deskedit.md), by hand it looks like this:

```json
"place": {
  "vinyl": { "coverX": 10, "coverY": -5, "buttonsSize": 1.2 },
  "card": { "infoY": 4 }
}
```

The parts are `cover`, `info` (title and artist), `progress`, `time`, `buttons` and `volume`. Add `X`, `Y` or `Size` to the name.

**Colors from the cover:** `"fromCover": true` in `colors`. It works when the cover is a file on your disk, browsers usually do that. If it's not, your normal colors stay.

**Blurred cover behind the card:** `"backdrop": 0.8` in `colors`.

**Long titles:** `"marquee": true` in `text` makes them roll.

`bar` and `minimal` don't fold, they are small already.

One player shows up twice? Put its name into `stack.ignore`. Names are in `playerctl -l`.

## Lyrics

| block | what |
|---|---|
| `source` | which players to ignore |
| `silence` | fade out when it gets quiet |
| `fetch` | server and search |
| `sync` | `offsetMs`, plus is earlier |
| `plain` | songs without timestamps, the timing is a guess |
| `layout` | `list` or one `line`, how many lines |
| `text`, `line`, `colors`, `background` | looks |
| `texts` | all the notes |

They come from [lrclib.net](https://lrclib.net), so it gets the artist, title and length of what you play. Don't want that? `"enabled": false`, or your own server in `fetch.server`.

## Side panel

`sidepanel/sidepanel.json`

| section | what |
|---|---|
| `user` | name and avatar |
| `panel` | side, size, border |
| `apps` | the column with apps |
| `greeting` | texts by time of the day |
| `info` | the line under the greeting |
| `actions` | buttons at the top |
| `presets` | what each tile does |
| `sections` | what is in the panel and in which order |

**Commands** can be written three ways:

```json
"run": "pavucontrol"
```

```json
"run": ["kitty", "-e", "htop"]
```

```json
"run": { "sh": ["first line", "second line"] }
```

The second one is only for tiles and doesn't use a shell.

**Tile keys**

| key | what |
|---|---|
| `title`, `icon`, `sub`, `align` | looks |
| `toggleCmd` or `run` | left click |
| `rightCmd` | right click |
| `stateCmd` | first line `on` or `off`, second line is the small text |
| `requires` | show the tile only if this program exists |
| `closeOnClick` | close the panel after a click |
| `alwaysActive` | always lit |
| `color`, `activeColor`, `textColor`, ... | its own colors |

A preset alone does nothing, add its `id` to `items` with `row`, `col` and `span`. The grid has 4 columns, `span: 2` is half of the width.

**Your own text under the greeting:**

```json
"info": [
  "uptime",
  { "cmd": "uname -r", "label": "Kernel" }
]
```

**Move the panel to the right:** `"side": "right"` in `panel`.

**No app column:** `"enabled": false` in `apps`.

**Another terminal** for htop and friends: `"terminal": ["foot"]` in `apps`.

**Sliders or player first:** change the order in `sections`.

## System panel

`sysmon/sysmon.json`

| section | what |
|---|---|
| `sections` | order, remove a name and it's gone |
| `update` | how often |
| `history` | how long the graphs are |
| `sensors` | which disk and temperature file |
| `header.buttons` | buttons at the top |
| `procs` | how many processes, when they turn red |
| `hints.show` | small explanations under the sections |

**No temperature?** Intel and AMD sensors are found by themselves. For something else put the path into `sensors.cpuTemp`, a star works for numbers that change after a reboot:

```sh
grep . /sys/class/hwmon/hwmon*/name
```

**Longer graphs:** `history.seconds`, up to 3600. They are collected by `sysmon-history.sh` from autostart.

**One more button:**

```json
"buttons": [
  { "icon": "chart", "cmd": "kitty -e htop" },
  { "icon": "settings", "cmd": "pavucontrol" }
]
```

## Calendar

`calendar/calendar.json`

| section | what |
|---|---|
| `sections` | order, remove what you don't need |
| `clock.seconds` | seconds next to the clock |
| `grid` | cell size, week numbers, days of other months |
| `counters`, `moon`, `upcoming` | cards below the month |
| `holidays` | `list` is holidays, `my` is yours |
| `labels` | all the texts |

**Another language.** Translate `labels` and add these. Months need 12 names, weekdays 7, starting from Monday:

```json
"months": ["Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August", "September", "Oktober", "November", "Dezember"],
"monthsOf": ["Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August", "September", "Oktober", "November", "Dezember"],
"weekdays": ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"],
"weekdaysFull": ["Montag", "Dienstag", "Mittwoch", "Donnerstag", "Freitag", "Samstag", "Sonntag"]
```

`monthsOf` is for dates, some languages change the word there.

## Pet

`pet/pet.json`

| section | what |
|---|---|
| `scale`, `facing`, `pixelArt` | how it looks |
| `peaceful`, `hardcore` | can it break |
| `physics` | gravity, bounce, throws |
| `wander` | walking |
| `sprites`, `sounds` | your own gifs and sounds |
| `menu` | right click menu |
| `brain` | talking, needs Ollama |
| `platforms` | walking on windows |
| `music` | dancing |
| `workspaces` | following you, switching workspaces |

**A calm pet:** `peaceful` true, `wander.enabled` false, `workspaces.allowSwitch` false, `music.enabled` false.

**Only a pet, no AI:** `brain.enabled` false.

**Not over fullscreen:** `alwaysOnTop` false.

**It sleeps when nobody touches it:** `effects.sleepAfterMs`, 60000 is a minute.

**Timer with a name:** `{ "label": "Tea", "action": "timer:5:tea" }` in `menu`.

**What the AI can do:** `brain.autonomy.actions` is by itself, `brain.commands` is programs you can ask it to open. Nothing outside these lists. Screenshots are off, see `brain.look`.
