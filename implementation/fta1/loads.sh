#!/bin/bash
# FT-A1 (E-593): the loads counted, one fresh process each, under the move-1 modes (0 the present walk, 7 the shadow log:
# the walk in full on the state by "could join", 11 the switch): the library, the library loaded late after E-515's plain
# work, the ODE port, the forks, NetworkDynamics. An image already written (a warm-up per environment, the build's
# default mode). statediff between 7 and 11 (statecmp.jl); the switch's fast paths that 7 clears asked by harm.jl.
#     tools-local/onnode.sh -c 4 -t 2:00:00 -- bash <this> <label> [loads…]
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1; shift; ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true
JT=${JT:-wt/fta1-julia}; J=$R/$JT/julia
export JULIA_DEPOT_PATH=$R/${DEPOT:-wt/fta1-depot}:$R/.julia-depot:
CSV=$R/experiments/interfaces/App/data/sample.csv
O=$H/logs/loads-$label; mkdir -p $O; L=$H/logs/loads-$label.txt
echo "# loads $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $JT $(git -C $R/$JT log -1 --format=%h)$(git -C $R/$JT diff --quiet || echo +dirty) TraitWorld $(git -C $R/wt/fta1-tw log -1 --format=%h)$(git -C $R/wt/fta1-tw diff --quiet || echo +dirty) TDE $(git -C $R/wt/fta1-tde log -1 --format=%h) forks $(git -C $R/forks log -1 --format=%h) ndport $(git -C $R/ndport log -1 --format=%h)" > $L
jl() { nice -n 10 $J --startup-file=no "$@"; }
for ld in ${@:-lib late ode forks nd}; do
  case $ld in
    lib) P=$R/wt/fta1-tw; A="TraitWorld" ;;
    late) P=$H/env-lib; A="late $CSV TraitWorld" ;;
    ode) P=$H/env-demo; A="TraitDifferentialEquations" ;;
    forks) P=$H/env-forks; A="CSV DataFrames" ;;
    nd) P=$H/env-nd; A="NetworkDynamics" ;;
  esac
  jl --project=$P -e "using ${A##* }" > $O/warm-$ld.txt 2>&1 || echo "warm-up $ld failed" >> $L
  for m in 0 7 11; do
    JULIA_MEMBERSHIP_MOVE1=$m JULIA_MEMBERSHIP_SHADOW_LOG=1 JULIA_MEMBERSHIP_REPLAY_LOG=1 jl --project=$P $H/count.jl $O/dump-$ld-$m.txt $A > $O/count-$ld-$m.txt 2> $O/replay-$ld-$m.txt
    echo "## $ld move1=$m: $(grep '^COUNT ' $O/count-$ld-$m.txt | tr '\n' ' ')" >> $L
    echo "   replays by kind: $(grep -oE '^replay [svo]' $O/replay-$ld-$m.txt | sort | uniq -c | tr '\n' ' ')  shadow lines $(grep -c '^shadow disagreement' $O/replay-$ld-$m.txt)" >> $L
    # (the replay log is large: kept as its summary only)
    grep -E '^(shadow|walk|activation)' $O/replay-$ld-$m.txt | cut -c1-600 > $O/walks-$ld-$m.txt
    grep -q '^COUNT ' $O/count-$ld-$m.txt || tail -c 3000 $O/replay-$ld-$m.txt > $O/failed-$ld-$m.txt
    rm -f $O/replay-$ld-$m.txt
    [ -f $O/dump-$ld-$m.txt.ended ] && mv $O/dump-$ld-$m.txt.ended $O/ended-$ld-$m.txt
  done
  echo "## $ld statediff 7 against 11: $(jl $H/statecmp.jl $O/dump-$ld-7.txt $O/dump-$ld-11.txt)" >> $L
  jl $H/statecmp.jl $O/dump-$ld-7.txt $O/dump-$ld-11.txt list > $O/statediff-$ld.txt
  JULIA_MEMBERSHIP_MOVE1=11 jl --project=$P $H/harm.jl $O/statediff-$ld.txt $A >> $L 2>&1
  echo "## $ld could join's cost, the present walk (0) against the switch (11): $(jl $H/statecmp.jl $O/dump-$ld-0.txt $O/dump-$ld-11.txt)" >> $L
  for a in 0 7; do
    echo "## $ld ended instances, $a against 11: only in $a $(comm -23 $O/ended-$ld-$a.txt $O/ended-$ld-11.txt | wc -l), only in 11 $(comm -13 $O/ended-$ld-$a.txt $O/ended-$ld-11.txt | wc -l)" >> $L
    comm -3 $O/ended-$ld-$a.txt $O/ended-$ld-11.txt | sed "s/^\t/  only in 11: /; t; s/^/  only in $a: /" | head -40 >> $L
  done
  rm -f $O/dump-$ld-*.txt
done
echo "# after $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
