#!/bin/sh
dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"
file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"

case "$1" in
    region)
        geom="$(slurp -b 2E344088 -c 88C0D0 -s 88C0D022 -w 2)" || exit 0
        grim -g "$geom" "$file"
        ;;
    *)
        grim "$file"
        ;;
esac

wl-copy < "$file"
notify-send -i "$file" "Screenshot" "Saved to $file"
