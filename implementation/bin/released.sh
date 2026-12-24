#!/bin/bash
# released.sh: released.jl on Julia 1.13.2 as juliaup installs it, and its bundle run alone (alone.sh)
R=/p/projects/coen/julia-trait-bound; H=$R/wt/bin-exp/implementation/bin; J=$(ls -d ~/.julia/juliaup/julia-1.13.2*)/bin/julia; O=$R/wt/bin-root/out/released
export JULIA_DEPOT_PATH=$R/wt/bin-depot-released:$R/.julia-depot: JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/bin-tmp
{ hostname; date -Is; $J -v; $J --startup-file=no $H/released.jl $O; echo "exit $?"
$H/alone.sh $O $TMPDIR /app/bin/released; echo "alone: exit $?"; (cd $O; find . -type f -path './lib*' | sort | head -40)
echo "its run opens: $(strace -f -z -e trace=openat $O/bin/released 2>&1 | grep -oE 'libopenblas[^"]*' | sort -u)"
echo "processors: $(strings -a $O/bin/released | grep -m1 '^generic;')"; } > $H/logs/released.log 2>&1; cat $H/logs/released.log
# 794: with a JLL package the released build refuses
{ hostname; date -Is; $J -v; rm -rf $TMPDIR/env_released; cp -r $H/../w135/env_jll $TMPDIR/env_released; $J --startup-file=no --project=$TMPDIR/env_released $H/released.jl $O-jll Libiconv_jll 2>&1 | grep -E '^Error #|^Trim|^    @ .*init|__init__|bundle|holds' | cut -c1-200; } > $H/logs/released-jll.log 2>&1; cat $H/logs/released-jll.log
