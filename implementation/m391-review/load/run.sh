#!/bin/bash
# fuzz.jl with single interrupts, many seeds per build; a run not ended after LIM s has its threads' stacks taken by gdb, then is killed
. /p/projects/coen/julia-trait-bound/wt/m391r-exp/implementation/m391-review/lib.sh
[ -n "${XTREE:-}" ] && { eval "$(declare -f tree | sed 's/^tree /tree0 /')"; tree() { case $1 in x) echo $XTREE;; *) tree0 $1;; esac; }; }
D=$R/wt/hang391; L=$D/logs; LIM=${LIM:-150}
echo "# hang391 $(date -Is) $(hostname) load $(cut -d' ' -f1-2 /proc/loadavg) seeds $SEEDS how ${HOW:-once}"
one() { b=$1 s=$2 h=$3; o=$L/$TAG$b-$s-$h.txt
  env $(cat $D/env-$TAG$b) RV_SO=$D/st-$TAG$b.so $J -t 3,1 --startup-file=no $H/prog/fuzz.jl $s $h ${N:-60} > $o 2>&1 & p=$!
  t=0; while kill -0 $p 2>/dev/null && [ $t -lt $LIM ]; do sleep 1; t=$((t+1)); done
  if kill -0 $p 2>/dev/null; then echo "$b $s $h: HANG"; gdb -p $p -batch -ex 'set pagination off' -ex 'thread apply all bt 45' > $o.gdb 2>&1; kill -9 $p; wait $p 2>/dev/null
  else wait $p; rc=$?; r=$(grep -aE 'WHOLE|TASKS DO' $o | cut -c1-200 | head -1); case "$r" in *": WHOLE"*) [ $rc = 0 ] && rm $o; echo "$b $h whole-$rc";; *) echo "$b $s $h: exit $rc $r";; esac; fi; }
export -f one; export D L LIM H R N TAG
for b in $B; do warm $b; gcc -O1 -shared -fPIC -I $(tree $b)/usr/include/julia -o $D/st-$TAG$b.so $H/prog/state.c; echo "$(envof $b) $(off $b)" > $D/env-$TAG$b; echo "# $b $(rev_ $b)"
  J=$(tree $b)/julia; export J; for s in $SEEDS; do echo "$b $s ${HOW:-once}"; done | xargs -P ${PAR:-10} -L1 bash -c 'one $0 $1 $2' | sort | uniq -c; done
