#!/usr/bin/env bash
# Installs the packages for my config. Arch and friends only, everything is from the official repos.
# pacman shows the list and asks before it does anything.
#
#   ./packages.sh                     what all modules need
#   ./packages.sh --all               plus the nice to have ones
#   ./packages.sh calendar sysmon     only for these modules
#   ./packages.sh --list              just print the names
#
# It installs packages and nothing else. To copy the config see README.md or install.sh

common="hyprland quickshell ttf-jetbrains-mono-nerd"

declare -A need=(
    [wallpaper_parallax]="cava"
    [sidepanel]="wireplumber networkmanager brightnessctl power-profiles-daemon wofi util-linux"
    [sysmon]="bash gawk util-linux"
    [calendar]=""
    [clipboard]="cliphist wl-clipboard file"
    [pet]=""
    [deskedit]="cava"
    [jsonedit]=""
    [parallax_generator]="python python-onnxruntime-cpu python-opencv python-numpy python-scipy"
)
declare -A extra=(
    [wallpaper_parallax]="gsfonts qt6-multimedia mpv"
    [sidepanel]="bluez-utils blueman nm-connection-editor pavucontrol swaync hyprshot xdg-user-dirs qt6-imageformats"
    [sysmon]="kitty htop"
    [clipboard]="wl-clip-persist"
    [pet]="ollama grim pipewire-audio libnotify"
    [deskedit]="qt6-multimedia"
)
# the generator is heavy and not everyone needs it, so ask for it by name
default=(wallpaper_parallax sidepanel sysmon calendar clipboard pet deskedit jsonedit)

all=0 list=0 pick=()
for a in "$@"; do
    case "$a" in
        --all) all=1 ;;
        --list) list=1 ;;
        -h|--help) sed -n '2,/^$/s/^# \{0,1\}//p' "$0"; exit 0 ;;
        *)
            [[ -v need[$a] ]] || { echo "no such module: $a (have: ${default[*]} parallax_generator)"; exit 1; }
            pick+=("$a") ;;
    esac
done
(( ${#pick[@]} )) || pick=("${default[@]}")

names=
for m in "${pick[@]}"; do
    [ "$m" = parallax_generator ] || names+=" $common"
    names+=" ${need[$m]}"
    (( all )) && names+=" ${extra[$m]}"
done
mapfile -t pkgs < <(tr -s ' ' '\n' <<< "$names" | sed '/^$/d' | sort -u)

if (( list )); then
    printf '%s\n' "${pkgs[@]}"
    exit 0
fi
command -v pacman >/dev/null 2>&1 || {
    echo "no pacman here. take the names and look for them in your distro:"
    printf '  %s\n' "${pkgs[@]}"
    exit 1
}
sudo pacman -S --needed "${pkgs[@]}"
