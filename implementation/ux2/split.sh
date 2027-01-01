#!/bin/bash
# where the build's time goes, coarsely: at a prompt, the check of main and then the whole build, twice; the written session's binary against the
# session's output on three files; plain Julia's own trimmed build again.        tools-local/onnode.sh -c 4 -m 32G -t 30:00 -- <this>
source "$(dirname "$0")/common.sh"; X=$U/split; rm -rf $X; workdir $X/s
{ header
{ awk '/^#-- 7 the binary/{exit} {print}' $H/sessions/written.jl
  printf '#-- check of main\nfully_typed(main, (Vector{String},));\n#-- check again\nfully_typed(main, (Vector{String},));\n#-- build 1\nmake_executable(main, "decay")\n#-- build 2\nmake_executable(main, "decay2")\n'; } > $X/split.jl
session $X/s $X/split.jl s; tail -8 $X/s/s.tsv
echo "== the written binary against the session's analyze"
cd $X; awk '/^#-- 7 one function of a path/{f=0} {print} ' /dev/null; awk '/^#-- 7 the binary/{exit} {print}' $H/sessions/written.jl > defs.jl
for f in visit1 visit2 full; do mkdir -p $f/s $f/b; cp s/*.csv $f/s/; cp s/*.csv $f/b/
  (cat defs.jl; echo "open(\"out.txt\", \"w\") do io; redirect_stdout(() -> analyze(\"$f.csv\"), io); end") > $f.jl
  (cd s && $J --startup-file=no --project=. -e 'cd(ARGS[1]); include(ARGS[2])' $X/$f/s $X/$f.jl > $X/$f.log 2>&1); (cd $f/b; $X/s/decay $f.csv > out.txt)
  for x in out.txt hist.png fit.png; do cmp -s $f/s/$x $f/b/$x && echo "$f $x identical" || echo "$f $x DIFFERS"; done; done
echo "== plain Julia v1.13.2, its trimmed build of the plain program"
V=$R/julia-vanilla; P=$X/plain; mkdir -p $P; cp $R/wt/ux1-root/work-plain/{Project,Manifest}.toml $P/; a=$(date +%s)
(cd $P; JULIA_DEPOT_PATH=$R/wt/ux1-depot-plain:$R/.julia-depot $V/julia -t 1 -J $V/usr/lib/julia/sys.so --startup-file=no --history-file=no --project=. --output-o plain-o.a --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $V/test/trimming/juliac-buildscript.jl $I/ux1/plain-program.jl --output-exe true > full.log 2>&1
  echo "exit $? after $(( $(date +%s) - a )) s"; grep -c '^Verifier error' full.log; grep '^Trim verify finished' full.log)
header; } > $L/split.log 2>&1; cat $L/split.log
