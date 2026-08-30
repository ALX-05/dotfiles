#!/usr/bin/env bash 

green="#b8bb26" 
yellow="#fabd2f" 
orange="#fe8019" 
red="#cc241d" 

read total used cache available<<< "$(free -b | awk '/Mem:/ {print $2, $3, $6, $7}')" 

# safety fallback 
total=${total:-1} 
used=${used:-0}
cache=${cache:-0} 
available=${available:-0}

# convert to GB with decimals 
used_gb=$(awk -v u="$used" 'BEGIN { printf "%.1f", u/1024/1024/1024 }') 
total_gb=$(awk -v t="$total" 'BEGIN { printf "%.1f", t/1024/1024/1024 }') 
cache_gb=$(awk -v t="$cache" 'BEGIN { printf "%.1f", t/1024/1024/1024 }') 
available_gb=$(awk -v t="$available" 'BEGIN { printf "%.1f", t/1024/1024/1024 }') 

# usage percent (float-safe) 
usage=$(awk -v u="$used" -v t="$total" 'BEGIN { printf "%.1f", (u/t)*100 }') 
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

#echo "RAM: <span color=\"$color\">${used_gb}G(${cache_gb}G)</span>/${total_gb}G(${available_gb}G) |"
echo "[ RAM: <span color=\"$color\">${used_gb}G</span>/${total_gb}G(${available_gb}G) ]"
