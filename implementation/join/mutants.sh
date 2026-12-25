#!/bin/bash
# decl: the repairs broken on purpose (mutants.py), each on the corpus rows that must catch it: a row that must be refused passes.
#     tools-local/onnode.sh -c 16 -m 90G -t 2:00:00 -- env bash wt/join-exp/implementation/join/mutants.sh <label> [mutant…]
H=$(cd "$(dirname "$0")/../decl" && pwd); W=$(cd "$H/../../.." && pwd); export JT=${JT:-$W/join-julia} H W L=$W/$(basename ${LIB:-join-tw}) label=$1; shift; mkdir -p $W/join-depot/mut
one() { k=$1; M=$W/join-depot/mut/decl-m-$label-$k; rm -rf $M; mkdir -p $M; cp -r $L/{src,Project.toml} $M/; [ -f $L/Manifest.toml ] && cp $L/Manifest.toml $M/
  rows=$(python3 $H/../chk4/mutants.py $k $M/src/bounds.jl) || { echo "$k: NOT MADE"; return; }
  [ "$rows" = gate ] && { SETTING=off LIB=$M; J="$JT/julia --startup-file=no"; JULIA_DEPOT_PATH=$W/join-depot/mut/d-$label-$k:$W/../.julia-depot: JULIA_LOAD_PATH="@:@stdlib" $J --project=$M $H/../gates/n268_ordinary_code.jl > $H/logs/mut-$label-$k.log 2>&1; echo "$k: $(grep -q '^n268: OK' $H/logs/mut-$label-$k.log && echo 'NOT CAUGHT' || echo "caught by $(grep '^FAIL' $H/logs/mut-$label-$k.log | cut -d: -f1 | cut -d' ' -f3- | tr '\n' ';')") (gate n268)"; rm -rf $M $W/join-depot/mut/d-$label-$k; return; }
  LIB=$M DEPOT=$W/join-depot/mut/d-$label-$k JOBS=2 bash $H/stage.sh rows.sh mut-$label-$k $rows > $M.out 2>&1
  g=$H/logs/rows-mut-$label-$k.log; c=$(grep -E '^(CF|M).* (FAIL|XFAIL|ERROR)' $g | cut -d' ' -f1 | tr '\n' ' '); n=$(grep -cE '^(CF|M)[0-9]' $g)
  echo "$k: $([ -n "${c// }" ] && echo "caught by $c" || echo "NOT CAUGHT") (rows $rows; $n run)"; mv $g $M.log; rm -rf $M $W/join-depot/mut/d-$label-$k; }
export -f one
([ $# -gt 0 ] && printf '%s\n' "$@" || python3 $H/../chk4/mutants.py list) | xargs -P ${PAR:-7} -I{} bash -c 'one {}' | tee $H/../join/logs/mutants-$label.log
