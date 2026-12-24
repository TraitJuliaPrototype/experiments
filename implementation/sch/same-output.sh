#!/bin/bash
# same-output.sh: the workflow in a session and in the binary a target session built (times.sh, work-1): text and PNG files, byte for byte
R=/p/projects/coen/julia-trait-bound; H=$R/wt/sch-exp/implementation/sch; W=$R/wt/sch-tmp/same; rm -rf $W; mkdir -p $W/{s,b}; cd $W
{ hostname; date -Is
awk '/^#-- 7 the binary/{exit} {print}' $H/sessions/target.jl > defs.jl
for f in visit1 visit2 full; do
  for d in s b; do cp $H/../ux1/data/*.csv $d/; done
  (cat defs.jl; echo "open(\"out.txt\", \"w\") do io; redirect_stdout(() -> analyze(\"$f.csv\"), io); end") > $f.jl
  PROJ=$R/wt/sch-root/work $H/j.sh -e 'cd(ARGS[1]); include(ARGS[2])' $W/s $W/$f.jl > $f.session.log 2>&1; echo "session exit $?"
  (cd b; $R/wt/sch-root/work-1/decay $f.csv > out.txt; echo "binary exit $?")
  for x in out.txt hist.png fit.png; do cmp s/$x b/$x && echo "$f $x identical ($(stat -c %s b/$x) bytes)"; done
done; } > $H/logs/same-output.log 2>&1; cat $H/logs/same-output.log
