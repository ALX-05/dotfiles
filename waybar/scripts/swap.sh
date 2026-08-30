#!/usr/bin/env bash

green="#b8bb26"
yellow="#fabd2f"
orange="#fe8019"
red="#cc241d"

read total used <<< "$(free -b | awk '/Swap:/ {print $2, $3}')"

# safety fallback
total=${total:-1}
used=${used:-0}

# convert to GB with decimals
used_gb=$(awk -v u="$used" 'BEGIN { printf "%.1f", u/1024/1024/1024 }')
total_gb=$(awk -v t="$total" 'BEGIN { printf "%.1f", t/1024/1024/1024 }')

# usage percent (float-safe)
usage=$(awk -v u="$used" -v t="$total" 'BEGIN { printf "%.1f", (t > 0 ? (u/t)*100 : 0) }')
usage_int=${usage%.*}

# color selection
if (( usage_int < 40 )); then
  color=$green
elif (( usage_int < 70 )); then
  color=$yellow
elif (( usage_int < 90 )); then
  color=$orange
else
  color=$red
fi

echo "[ SWAP: <span color=\"$color\">${used_gb}G</span>/${total_gb}G ]"
