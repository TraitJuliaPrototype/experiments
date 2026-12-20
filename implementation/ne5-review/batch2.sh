#!/bin/bash
# Question 5: julia wt/ne5r-julia (next 0d77133d45 merged with ne4-review 20b48b0ba0, d6bdd51ceb), TraitWorld ne5-merge
# (ne5 333f358 merged with unified 47e4f2b: no change) in wt/ne5r-tw, a depot of its own: the corpus's 163 rows with the
# bounds engine, the review's rows, both cores, gates n130 to n132 from experiments main (the setting off, then on).
#     tools-local/onnode.sh -c 4 -t 3:00:00 -m 24G -- bash wt/ne5r-exp/implementation/ne5-review/batch2.sh
H=$(cd "$(dirname "$0")" && pwd); R=$(cd $H/../../../.. && pwd)
export JT=$R/wt/ne5r-julia DEPOT=$R/wt/ne5r-depot-next
mkdir -p $DEPOT
ROWS=$H/../must-refuse/rows bash $H/rows.sh corpus-next
bash $H/rows.sh next-r1
bash $H/cores.sh next-r1
source $R/env.sh > /dev/null 2>&1
for s in off on; do
  if [ $s = on ]; then export JULIA_LOAD_PATH="@:$H/../ne5/prefs-on:@stdlib"; else export JULIA_LOAD_PATH="@:@stdlib"; fi
  { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), julia $(git -C $JT rev-parse --short HEAD), TraitWorld $(git -C $R/wt/ne5r-tw rev-parse --short HEAD), experiments main $(git -C $R/experiments rev-parse --short HEAD), setting $s"
    JULIA_DEPOT_PATH=$DEPOT-gates-$s:$R/.julia-depot: LIB=wt/ne5r-tw nice -n 10 $R/experiments/implementation/gates/run_all.sh $JT 'n13[012]_*'; echo "exit $?"; } > $H/logs/gates-next-$s.log 2>&1
  tail -3 $H/logs/gates-next-$s.log
done
