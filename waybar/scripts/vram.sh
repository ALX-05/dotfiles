#!/usr/bin/env bash

green="#b8bb26"
yellow="#fabd2f"
orange="#fe8019"
red="#cc241d"

read used total <<< "$(nvidia-smi --query-gpu=memory.used,memory.total --format=csv,noheader,nounits 2>/dev/null)"

used=${used:-0}
total=${total:-1}

used_gb=$(awk -v u="$used" 'BEGIN { printf "%.1f", u/1024 }')
total_gb=$(awk -v t="$total" 'BEGIN { printf "%.1f", t/1024 }')

usage=$(awk -v u="$used" -v t="$total" 'BEGIN { printf "%.1f", (u/t)*100 }')
usage_int=${usage%.*}

if (( usage_int < 40 )); then
  color=$green
elif (( usage_int < 70 )); then
  color=$yellow
elif (( usage_int < 90)); then
  color=$orange
else
  color=$red
fi

echo "[ VRAM: <span color=\"$color\">${used_gb}G</span>/${total_gb}G ]"
