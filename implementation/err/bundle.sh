#!/bin/bash
# the target without its handler, built with `bundle = true` and moved: an uncaught error is the same line.   tools-local/onnode.sh -c 4 -m 20G -- bash <this>
export WORK=/p/projects/coen/julia-trait-bound/wt/err-root2/work DEPOT=/p/projects/coen/julia-trait-bound/wt/err-depot-sch:/p/projects/coen/julia-trait-bound/.julia-depot
source /p/projects/coen/julia-trait-bound/wt/err-exp/implementation/err/env.sh
sed 's/^make_executable(main, "decay")$/make_executable(main, "decay"; bundle = true)/' $EH/sessions/target-no-handler.jl > $TMPDIR/target-bundle.jl
bash $EH/session.sh target-bundle $TMPDIR/target-bundle.jl
cd $(dirname $WORK)/run-target-bundle; rm -rf moved; mkdir moved; mv decay moved/; cd moved
{ head_of; ls decay decay/bin
for a in visit1.csv wrong.csv wrongtype.csv none.csv ""; do [ -z "$a" ] || cp ../$a . 2>/dev/null
  echo "--- decay/bin/decay $a"; env -i decay/bin/decay $a > out.txt 2> err.txt; c=$?; sed 's/^/out: /' out.txt; sed 's/^/err: /' err.txt | cut -c1-300 | head; echo "exit $c"; done; } > $EH/logs/binary-target-bundle.log 2>&1
