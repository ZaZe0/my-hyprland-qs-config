#!/usr/bin/env bash
# talks to cliphist for the clipboard panel
#   list N            lines "P|H <tab> id <tab> preview" (P = pinned, H = history)
#   copy  P|H id      put it into the clipboard
#   pin   id          pin from history
#   del   P|H id      delete (P = unpin)
#   thumb P|H id      path to the picture
#   wipe              clear the history, pins stay
set -u
umask 077
DATA="${QS_CLIP_DATA:-$(cd "$(dirname "$0")/.." && pwd)/data}"
PINS="$DATA/pins"; THUMBS="$DATA/thumbs"
mkdir -p "$PINS" "$THUMBS"

check() { [[ "$1" =~ ^[0-9a-f]+$ ]] || { echo "bad id" >&2; exit 2; }; }

case "${1:-}" in
list)
    while IFS= read -r m; do
        id=${m##*/}; id=${id%.meta}
        [ -f "$PINS/$id" ] && printf 'P\t%s\t%s\n' "$id" "$(cat "$m")"
    done < <(ls -t "$PINS"/*.meta 2>/dev/null)
    hist=$(cliphist -preview-width "${2:-400}" list | tr -d '\0')
    [ -n "$hist" ] && printf '%s\n' "$hist" | sed 's/^/H\t/'
    # drop previews that are not in the history anymore
    declare -A live
    while IFS=$'\t' read -r id _; do [ -n "$id" ] && live[$id]=1; done <<< "$hist"
    for f in "$THUMBS"/*; do
        [ -f "$f" ] || continue
        b=${f##*/}; [ -n "${live[${b%%.*}]:-}" ] || rm -f "$f"
    done
    ;;
copy)
    check "$3"
    tmp=$(mktemp "$DATA/copy.XXXXXX"); trap 'rm -f "$tmp"' EXIT
    if [ "$2" = P ]; then cat "$PINS/$3" > "$tmp"; else cliphist decode "$3" > "$tmp"; fi || exit 1
    [ -s "$tmp" ] || exit 1
    mime=$(file -b --mime-type "$tmp")
    case "$mime" in image/svg+xml) mime=text/plain ;; image/*) ;; *) mime=text/plain ;; esac
    wl-copy -t "$mime" < "$tmp"
    ;;
pin)
    check "$2"
    tmp=$(mktemp "$DATA/pin.XXXXXX")
    if cliphist decode "$2" > "$tmp" && [ -s "$tmp" ]; then
        h=$(sha256sum "$tmp"); h=${h:0:16}
        cliphist -preview-width 400 list | awk -F '\t' -v id="$2" '$1 == id { sub(/^[^\t]*\t/, ""); print; exit }' > "$PINS/$h.meta"
        mv -f "$tmp" "$PINS/$h"
    else
        rm -f "$tmp"; exit 1
    fi
    ;;
del)
    check "$3"
    if [ "$2" = P ]; then rm -f "$PINS/$3" "$PINS/$3.meta"
    else printf '%s\t\n' "$3" | cliphist delete; rm -f "$THUMBS/$3"; fi
    ;;
thumb)
    check "$3"
    if [ "$2" = P ]; then printf '%s\n' "$PINS/$3"; exit; fi
    f="$THUMBS/$3"
    if [ ! -s "$f" ]; then
        if ! cliphist decode "$3" > "$f.$$" || ! mv -f "$f.$$" "$f"; then rm -f "$f.$$"; exit 1; fi
    fi
    printf '%s\n' "$f"
    ;;
wipe)
    cliphist wipe; rm -f "${THUMBS:?}"/*
    ;;
*)
    sed -n '2,8p' "$0"; exit 2 ;;
esac
