#!/bin/bash
# the case "constant, 2 threads" of gate n92b, N times per build: how often the child says nothing, or something wrong
D=/p/projects/coen/julia-trait-bound/wt/n92b-check; N=${N:-300}; P=${P:-8}
echo "$(hostname) load $(cat /proc/loadavg) $(date -Is) N=$N P=$P"
one() { # tree i
  o=$D/logs/$1-$2.txt
  N92B_MODE=constant JULIA_NUM_GC_THREADS=1 timeout 100 $R0/$1/julia --startup-file=no -t 2,0 --project=$PROJ -e "$(cat $D/child.jl)" > $o 2>&1; rc=$?
  if grep -q "RESULT true" $o; then [ $rc = 0 ] && k=ok || k="ok-but-exit-$rc"; elif [ ! -s $o ]; then k="silent-exit-$rc"; else k="other-exit-$rc"; fi
  [ "$k" = ok ] && rm $o; echo "$1 $k"
}
export -f one; export D R0=/p/projects/coen/julia-trait-bound/wt
export PROJ=/p/projects/coen/julia-trait-bound/wt/m440r-exp/implementation
for t in m440r-julia2 m368-julia; do
  export JULIA_DEPOT_PATH=$D/depot-$t:/p/projects/coen/julia-trait-bound/.julia-depot:
  $R0/$t/julia --startup-file=no --project=$PROJ -e 'using Traits'
  seq $N | xargs -P $P -I{} bash -c "one $t {}" | sort | uniq -c
done
