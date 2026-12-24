#!/bin/bash
# same-output.sh: the workflow in a session and in the final session's binary, on two files: the text and the PNG files byte for byte
R=/p/projects/coen/julia-trait-bound; H=$R/wt/ux1-exp/implementation/ux1; W=$R/wt/ux1-tmp/same; rm -rf $W; mkdir -p $W/{s,b}; cd $W
export JULIA_DEPOT_PATH=$R/wt/ux1-depot-off:$R/.julia-depot JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/ux1-tmp
{ hostname; date -Is
awk '/^#-- 7 the binary/{exit} {print}' $H/sessions/final.jl > defs.jl
for f in visit1 visit2 full; do
  for d in s b; do cp $H/data/$f.csv $d/; done
  sed 's/^t = TraitCSV.read("visit1.csv")/t = TraitCSV.read("'$f'.csv"; types = (Int[], Union{Missing, Float64}[], String[]))/' defs.jl > $f.jl
  (cd s; echo "analyze(\"$f.csv\")" | cat ../$f.jl - > run.jl; $R/wt/ops-julia2/julia --startup-file=no --project=$R/wt/ux1-root/work run.jl | tail -3 > out.txt; echo "session exit ${PIPESTATUS[0]}")
  (cd b; $R/wt/ux1-root/work/decay $f.csv > out.txt; echo "binary exit $?")
  for x in out.txt hist.png fit.png; do cmp s/$x b/$x && echo "$f $x identical ($(stat -c %s b/$x) bytes)"; done
done; } > $H/logs/same-output.log 2>&1
