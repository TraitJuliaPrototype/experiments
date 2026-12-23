#!/bin/bash
# chosen seeds of a probe of many.sh on several builds: seeds.sh "<seed>..." <build>...   Log: logs/seeds.log (the lines MIS, with the history)
source "$(dirname "$0")/env.sh"; S=$1; shift; L=$H/logs/seeds.log; : > $L
for b in "$@"; do (use $b; [ $b = vanilla ] && exit; ln -sfn $H/../m368/prog/pkgs/MD $DEP/pkgs/MD; ln -sfn $H/../w352-review/prog/pkgs/RP $DEP/pkgs/RP; $J --startup-file=no -e 'using MD,RP' >/dev/null 2>&1
  for s in $S; do timeout 300 $J --startup-file=no --depwarn=no $H/../m368-review/prog/dispatch.jl $s 1 2>/dev/null > $DEP/out/seed-$s; done) & done; wait
for s in $S; do for b in "$@"; do use $b; echo "== $s $(head_ $b)" >> $L; grep -E '^MIS|^dispatch' $DEP/out/seed-$s | cut -c1-300 >> $L; done; done
