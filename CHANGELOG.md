# Changelog

Versions start with 0 because it's still growing. Names and keys in the json files can change between them, so keep a copy of yours before updating.

## v0.5.0

The big cleaning. I went through all the code and found more than I wanted to.

New:
- `screens` in any wallpaper module, copy or widget: show it only on the monitors you want
- `Reload` button in `deskedit` when something else changed the file
- timers with a name: `pet remind 5 "tea"`, or `timer:5:tea` in the menu
- `apps.terminal` in the side panel, for apps like htop
- sensors of AMD processors are found by themselves

Fixed, the important ones:
- network speed in `sysmon` was hundreds of times too low, it counted packets
- both editors said "Saved" when the file could not be written
- `+` and `-` in `deskedit` lost their numbers, redo could bring back old settings
- the cat never did anything on its own
- without Ollama the cat showed an error for every song
- `install.sh` left clipboard pins in the backup

Fixed, the rest:
- the visualizer disappeared with an odd number of bars, and bass effects listened to the highs
- the cursor module did nothing with `hyprland.conf`
- lyrics could get stuck on a server that doesn't answer
- a video on two monitors played its sound twice
- turned off gifs were still loaded
- the wallpaper doesn't ask for the cursor when nothing moves
- the system panel didn't fit on small screens, and had holes without a battery or a gpu
- brightness slider on a desktop could find the light of your network card
- Wi-Fi name in other languages, Power tile on laptops without `performance`, Bluetooth tile hanging without its service
- the resize dot in `deskedit` could hide behind the edge, comments stay with their layers when you reorder them
- `jsonedit` kept running after you closed it, undo brings back lists with their comments
- song titles and lyrics are plain text now, no html

Changed:
- `update.historySec` and `update.background` in `sysmon.json` never worked, now it is `history.seconds` and `history.stepSec`
- `travel` of the cat stays on its own monitor

## v0.4.6

New:
- 10 clock styles (`clock.style`): text, stack, flip, digital, matrix, analog, ring, wheel, binary, words
- date above or below the clock, shadow or glow, background, 12 hour format
- all of it is in `deskedit`

Changed:
- every wallpaper module has its own folder: `wallpaper/clock`, `wallpaper/player` and so on. Take the whole `wallpaper_parallax`, `deskedit` and `jsonedit` together, the old editors look for files in the old places
- the code of `deskedit`, the player and the wallpaper is easier to read: no more lines with five things in them, big functions are split. It works the same

The default clock looks the same as before.

## v0.4.5

The player got a wardrobe.

New:
- 8 player styles (`player.style`): card, row, bar, poster, vinyl, circle, cassette, minimal
- move and scale every part of the player with the mouse, `Move parts` in `deskedit`
- seek bar as a line, a wave or segments (`player.progress`)
- colors from the cover and a blurred cover behind the card
- shuffle and repeat buttons, rolling long titles, text align, and a switch for every part
- examples for `hyprland.lua` next to every `hyprland.conf` one

Changed:
- all options of the motion styles, the cursor and copies are now written in `settings.json`, no need to look for them

The default player looks the same as before.

## v0.4.0

The wallpaper learned to move.

New:
- 7 motion styles (`parallax.motion`): smooth, spring, snake, swirl, push, edges, drift
- 9 schemes of who goes where (`parallax.spread`): normal, opposite, reverse, alternate, fan, side, spiral, sandwich, weave
- `parallax.axis`: move only sideways or only up and down
- all of it is in `deskedit`, and the layers move while you choose

Nothing changes until you pick a style, the defaults are the old behaviour.

## v0.3.0

New:
- `clipboard`: clipboard history with pictures, search and pins
- `deskedit`: move, resize, copy and add wallpaper widgets with the mouse
- copies of the clock, player, lyrics and visualizer (`copies` in the wallpaper settings)
- `Widgets` tile in the side panel
- `packages.sh` installs the packages
- docs for every config in `docs/`

Changed:
- new gifs and screenshots in the README

## v0.2.0

New:
- `jsonedit` is rewritten: modules on the left, switches, sliders, colors, undo
- lyrics fade out in silence, like the visualizer (`lyrics.silence`)

Fixed:
- the circle visualizer is in the center on any screen

## v0.1.0

The first public version: `wallpaper_parallax`, `sidepanel`, `sysmon`, `calendar`, `pet`, `jsonedit`, `parallax_generator` and `install.sh`.
