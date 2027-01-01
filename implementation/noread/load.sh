#!/bin/bash
# `using TraitWorld` in a new process, the head before and the stage by turns, 9 rounds (seconds, inside the process): logs/load.log.      tools-local/onnode.sh -c 4 -m 16G -t 0:40:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd)
one() { ( export A=$1; source $H/common.sh; $J --project=$WORK -e 't = time_ns(); using TraitWorld; println(round((time_ns() - t) / 1e9; digits = 3))' ); }
{ for a in base noread; do ( export A=$a; source $H/common.sh; header; $J --project=$WORK -e 'using TraitWorld' > /dev/null 2>&1; ls -l ${JULIA_DEPOT_PATH%%:*}/compiled/v*/TraitWorld/*.{ji,so} | awk '{s += $5} END {printf "the images: %.1f MB\n", s / 1e6}' ); done
for i in 1 2 3 4 5 6 7 8 9; do for a in base noread; do echo "$a	$(one $a)"; done; done; } > $H/logs/load.log 2>&1
for a in base noread; do echo "SUM $a, least and median: $(awk -v a=$a '$1 == a && NF == 2 {print $2}' $H/logs/load.log | sort -n | sed -n '1p;5p' | tr '\n' ' ')"; done | tee -a $H/logs/load.log
