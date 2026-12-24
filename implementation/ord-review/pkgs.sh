#!/bin/bash
# pkgs.jl over load orders on both trees.   onnode.sh -c 4 -m 20G -t 30:00 -- bash <this>
source "$(dirname "$0")/common.sh"; export JULIA_LOAD_PATH="$H/pkgs:@stdlib"
for t in base stage; do tree $t; echo "== $t"; for l in "OrO" "OrO OrU" "OrU OrO" "OrO OrL" "OrL OrO" "OrO OrLF" "OrLF OrO" "OrF OrL OrO OrLF" "OrO OrL OrLF"; do $J $H/pkgs.jl $l 2>&1 | head -12 | cut -c1-300; done; done > $W/pkgs.out
{ header; cat $W/pkgs.out; } > $H/logs/pkgs.log; cat $H/logs/pkgs.log
