#!/usr/bin/env bash

green="#b8bb26"
yellow="#fabd2f"
orange="#fe8019"
red="#cc241d"

usage=$(nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits 2>/dev/null)

usage=${usage:-0}

usage_f=$(awk -v u="$usage" 'BEGIN { printf "%.1f", u }')
usage_int=${usage_f%.*}

if (( usage_int < 40 )); then
  color=$green
elif (( usage_int < 70 )); then
  color=$yellow
elif (( usage_int < 90 )); then
  color=$orange
else
  color=$red
fi

echo "[ GPU: <span color=\"$color\">${usage_f}%</span> ]"
