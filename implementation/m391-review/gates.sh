#!/bin/bash
# m391-review: gates over builds (each in its own depot).    [BUILDS="next fix rfix" N=1 GATES="n203 … n220"] gates.sh <log>
. "$(dirname "$0")/lib.sh"; log=$H/logs/$1.log; head_ gates >> $log
for b in ${BUILDS:-next fix rfix}; do warm $b; echo "# $b: $(rev_ $b)" >> $log; for g in ${GATES:-n203 n204 n205 n206 n218 n220}; do
  f=$(ls $H/../gates/${g}_*.jl $R/wt/m494-exp/implementation/gates/${g}_*.jl 2>/dev/null | head -1); for k in $(seq ${N:-1}); do
  o=$(env $(envof $b) JULIA_LOAD_PATH=@:$R/wt/m391r-depot/b-$b/pkgs:@stdlib timeout -s KILL ${LIMIT:-200} $(tree $b)/julia --startup-file=no --project=$H/.. $f 2>&1); rc=$?
  echo "$b $g $k: exit $rc: $(echo "$o" | grep -aE 'ERROR|OK|^n218' | head -3 | cut -c1-300 | tr '\n' ' ')" | tee -a $log; done; done; done
