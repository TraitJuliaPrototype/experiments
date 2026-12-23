#!/bin/bash
D=/p/projects/coen/julia-trait-bound/wt/n92b-check; N=${N:-400}; P=${P:-8}; T=${T:-m368-julia}
echo "$(hostname) load $(cat /proc/loadavg) $(date -Is) N=$N P=$P $T: $*"
one() { o=$D/logs/$1-$2.out; e=$D/logs/$1-$2.err
  N92B_MODE=constant JULIA_NUM_GC_THREADS=1 timeout 100 $J --startup-file=no -t 2,0 --project=$PROJ -e "$(cat $D/$1.jl)" > $o 2> $e; rc=$?
  if grep -q "RESULT true" $o; then k=ok-$rc; elif [ ! -s $o ]; then k="silent-exit-$rc $(tr '\n' ' ' < $e | cut -c1-200)"; else k="other-exit-$rc"; fi
  [ "$k" = ok-0 ] && rm $o $e; echo "$1 $k"; }
export -f one; export D J=/p/projects/coen/julia-trait-bound/wt/$T/julia PROJ=/p/projects/coen/julia-trait-bound/wt/m440r-exp/implementation JULIA_DEPOT_PATH=$D/depot-$T:/p/projects/coen/julia-trait-bound/.julia-depot:
for v in "$@"; do seq $N | xargs -P $P -I{} bash -c "one $v {}" | sort | uniq -c; done
