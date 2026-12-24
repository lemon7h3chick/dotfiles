#!/usr/bin/env bash
dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"

monitors=$(hyprctl monitors -j)
active=$(jq -c '[.[].activeWorkspace.id]' <<< "$monitors")

# Boxes you can click: whole screens and visible windows
boxes() {
    jq -r '.[] | "\(.x),\(.y) \(.width / .scale | floor)x\(.height / .scale | floor)"' <<< "$monitors"
    hyprctl clients -j | jq -r --argjson ws "$active" '.[]
        | select(.mapped and (.hidden | not))
        | select(.workspace.id as $id | $ws | index($id))
        | "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"'
}

region=$(boxes | slurp) || exit 0    # Esc cancels
sleep 0.2                            # let the crosshair disappear

file="$dir/$(date +%F_%H%M%S).png"
grim -g "$region" "$file" &&
    wl-copy --type image/png < "$file" &&
    notify-send "Screenshot saved" "$file"
