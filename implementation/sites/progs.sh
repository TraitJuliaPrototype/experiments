#!/bin/bash
# the programs where facts mode loses, and plain code, in the arms given (parts 2 and 3).   logs/<LABEL>-<what>.log, logs/<LABEL>-sum.log
#   an arm is <julia>[+all][+memo]: +all --compile-by-facts=all, +memo the base's call site memo (JULIA_SITE_MEMO=1). The arms by turns, N runs of each after one that is not counted.
#   what: tails (../big/tails.jl), small and real (../mixed/boxed.jl), solve (../mixed/solve.jl), ode (../cycle/probes/ode.jl's times)
#   LABEL=memo N=3 WHAT="tails solve" tools-local/onnode.sh -c 12 -m 60G -t 1:30:00 -- bash <this> <arm> <arm> …
H=$(cd "$(dirname "$0")" && pwd); N=${N:-3}; W="${WHAT:-tails small real solve ode}"; T=$(mktemp -d); sed '/^const RT/,$d' $H/../cycle/probes/ode.jl > $T/ode.jl
one() { ( w=$1 v=$2; F=; export A=${v%%+*}; source $H/common.sh; upstream; export JULIA_LOAD_PATH="@:$I/mixed:@stdlib"
  case $v in *+all*) F=--compile-by-facts=all ;; esac; case $v in *+memo*) export JULIA_SITE_MEMO=1 ;; esac
  case $w in tails) S=$I/big/tails.jl ;; small|real) S="$I/mixed/boxed.jl $w" ;; solve) S=$I/mixed/solve.jl ;; ode) S=$T/ode.jl ;; esac
  $J -t1 $F --project=$UP $S 2>&1 | grep -v 'Precompiling\|precompiled' | sed "s/^/$v $3\t/"; ) }
for w in $W; do { for v in $*; do ( export A=${v%%+*}; source $H/common.sh; header ); done; for i in $(seq 0 $N); do for v in $*; do o=$(one $w $v $i); [ $i = 0 ] || echo "$o"; done; done; cat /proc/loadavg; } > $H/logs/$LABEL-$w.log 2>&1 & done; wait; rm -r $T
python3 $H/progsum.py $H/logs/$LABEL $W | tee $H/logs/$LABEL-sum.log
