#!/bin/bash
# chk1: the repairs broken on purpose (mutants.py), each on the corpus rows that must catch it: a row that must be refused passes.
#     tools-local/onnode.sh -c 16 -m 90G -t 2:00:00 -- env LIB=wt/chk1-snap bash wt/chk1-exp/implementation/chk1/mutants.sh <label> [mutant…]
H=$(cd "$(dirname "$0")" && pwd); W=$(cd "$H/../../.." && pwd); export H W L=$W/$(basename ${LIB:-chk1-tw}) label=$1; shift; mkdir -p $W/chk1-depot/mut
one() { k=$1; M=$W/chk1-depot/mut/chk1-m-$k; rm -rf $M; mkdir -p $M; cp -r $L/{src,Project.toml} $M/; [ -f $L/Manifest.toml ] && cp $L/Manifest.toml $M/
  rows=$(python3 $H/mutants.py $k $M/src/bounds.jl) || { echo "$k: NOT MADE"; return; }
  LIB=$M DEPOT=$W/chk1-depot/mut/d-$k JOBS=2 bash $H/stage.sh rows.sh mut-$label-$k $rows > $M.out 2>&1
  g=$H/logs/rows-mut-$label-$k.log; c=$(grep -E '^CB.* (FAIL|XFAIL|ERROR)' $g | cut -d' ' -f1 | tr '\n' ' '); n=$(grep -cE '^CB' $g)
  echo "$k: $([ -n "${c// }" ] && echo "caught by $c" || echo "NOT CAUGHT") (rows $rows; $n run)"; mv $g $M.log; rm -rf $M $W/chk1-depot/mut/d-$k; }
export -f one
([ $# -gt 0 ] && printf '%s\n' "$@" || python3 $H/mutants.py list) | xargs -P ${PAR:-7} -I{} bash -c 'one {}' | tee $H/logs/mutants-$label.log
