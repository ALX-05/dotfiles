#!/bin/bash

bars=("▁" "▂" "▃" "▄" "▅" "▆" "▇" "█")

# Gruvbox colors
green="#b8bb26"
yellow="#fabd2f"
orange="#fe8019"
red="#cc241d"

# Read CPU stats
mapfile -t stats < <(grep '^cpu[0-9]' /proc/stat)

state_file="/tmp/waybar_cpucores"

declare -A prev_total=()
declare -A prev_idle=()

# Load previous state
if [[ -f "$state_file" ]]; then
    while read -r cpu total idle; do
        [[ -z $cpu ]] && continue
        prev_total[$cpu]=$total
        prev_idle[$cpu]=$idle
    done < "$state_file"
fi

new_state=""
output=""

for line in "${stats[@]}"; do
    read -r cpu user nice system idle iowait irq softirq steal guest guest_nice <<< "$line"

    total=$((user + nice + system + idle + iowait + irq + softirq + steal))
    idle_total=$((idle + iowait))

    prev_t=${prev_total[$cpu]:-0}
    prev_i=${prev_idle[$cpu]:-0}

    diff_total=$((total - prev_t))
    diff_idle=$((idle_total - prev_i))

    if (( diff_total > 0 )); then
        usage=$((100 * (diff_total - diff_idle) / diff_total))
    else
        usage=0
    fi

    # Save state
    new_state+="$cpu $total $idle_total"$'\n'

    # Select bar height
    idx=$((usage * 7 / 100))
    (( idx > 7 )) && idx=7

    bar="${bars[$idx]}"

    # Select color
    if (( usage < 40 )); then
        color=$green
    elif (( usage < 70 )); then
        color=$yellow
    elif (( usage < 90 )); then
        color=$orange
    else
        color=$red
    fi

    output+="<span color=\"$color\">$bar</span>"
done

echo -e "$new_state" > "$state_file"

echo "[ CPU: $output ]"
