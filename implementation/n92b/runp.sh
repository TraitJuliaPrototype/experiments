#!/bin/bash
D=/p/projects/coen/julia-trait-bound/wt/n92b-check; N=${N:-600}; P=${P:-8}
echo "$(hostname) load $(cat /proc/loadavg) $(date -Is) N=$N P=$P plain.jl"
one() { o=$D/logs/p-$(basename $1)-$2.txt
  JULIA_NUM_GC_THREADS=1 timeout 100 $1/julia --startup-file=no -t 2,0 -e "$(cat $D/plain.jl)" > $o 2>&1; rc=$?
  if grep -q "RESULT true" $o; then k=ok-$rc; elif [ ! -s $o ]; then k="silent-exit-$rc"; else k="other-exit-$rc"; fi
  [ "$k" = ok-0 ] && rm $o; echo "$(basename $1) $k"; }
export -f one; export D; R0=/p/projects/coen/julia-trait-bound
for t in $R0/julia-vanilla $R0/wt/m368-julia; do export JULIA_DEPOT_PATH=$D/depot-$(basename $t):; seq $N | xargs -P $P -I{} bash -c "one $t {}" | sort | uniq -c; done
