#!/bin/bash
# Gate n240 (move 5, stage 1): the table's and the ODE's programs as trimmed binaries from images written with the bounds engine
# compiled in; each program's report names every entry it reaches with its verdict; no passed entry has an error; each binary
# prints its session's output.   tools-local/onnode.sh -c 4 -m 32G -t 40:00 -- bash wt/b5s1-exp/implementation/b5s1/n240.sh [table|ode ...]
B=$(cd "$(dirname "$0")" && pwd); W=$(cd "$B/../../.." && pwd); R=$(cd $W/.. && pwd); source $R/env.sh > /dev/null 2>&1; ulimit -c 0; export TW_ROOT=$R
T=$W/t527-julia; LIB=$W/b5s1-tw; bad=0; X=$R/experiments/implementation; O=$(mktemp -d)
for app in ${@:-table ode}; do
  D=$W/b5s1-depot-n240-$app; mkdir -p $D $B/logs; python3 $B/env.py $X/w156/env_demo $LIB $D/env $R
  export JULIA_PKG_OFFLINE=true JULIA_NUM_THREADS=1 JULIA_SESSION_STORE=0 JULIA_DEPOT_PATH=$D:$R/.julia-depot: JULIA_LOAD_PATH="@:$B/../ne8/prefs-on:@stdlib" B5R=$R
  {
  echo "node $(hostname), $(date -Is), julia $(git -C $T log -1 --format=%h), TraitWorld $(git -C $LIB log -1 --format=%h)$(git -C $LIB diff --quiet HEAD || echo +dirty)"
  a=; [ $app = table ] && { a=$O/t.csv; awk 'BEGIN { print "id,x,y,name"; for (i = 1; i <= 500; i++) printf "%d,%.3f,%.3f,n%d\n", i, i*0.1, 100-i*0.05, i%7 }' > $a; }
  $T/julia --startup-file=no --project=$D/env -e 'using TraitWorld; println("engine compiled in: ", TraitWorld._BOUNDS_COMPILED)'
  $T/julia --startup-file=no --project=$D/env $B/program.jl $app
  $T/julia -t 1 --startup-file=no --project=$D/env -e 'include(ARGS[1]); exit(main(ARGS[2:end]))' $X/w135/apps/$app.jl $a > $O/$app.ses
  JULIA_TREE=${T#$R/} DEPOT=$D NAME=n240-$app LOGDIR=$O OUTDIR=$O TW=${LIB#$R/} bash $X/w166/build_c.sh $app $D/env
  BL=$O/w166c-n240-$app.build.log; e=$(grep -c '^Error #' $BL); $O/w166c-n240-$app $a > $O/$app.bin; x=$?
  cmp -s $O/$app.ses $O/$app.bin && same=yes || same=no
  echo "binary $app: errors $e, exit $x, output equal: $same"
  } > $B/logs/n240-$app.log 2>&1
  L=$B/logs/n240-$app.log; grep -E "^program $app|^binary $app|^engine" $L
  { grep -q "^engine compiled in: true" $L && grep -qE "^program $app: errors 0, entries [1-9][0-9]*, passed entries with an error 0$" $L &&
    grep -q "^binary $app: errors 0, exit 0, output equal: yes$" $L && [ -s $O/$app.ses ]; } || bad=1
done
rm -rf $O
[ $bad = 0 ] && echo "n240: OK" || { echo "n240: FAILED"; exit 1; }
