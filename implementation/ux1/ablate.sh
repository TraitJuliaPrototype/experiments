#!/bin/bash
# ablate.sh: every variant of ablate.py asked, six at a time (SET=off|on)
R=/p/projects/coen/julia-trait-bound; H=$R/wt/ux1-exp/implementation/ux1; SET=${SET:-off}; W=$R/wt/ux1-root/work; [ "$SET" = on ] && W=$R/wt/ux1-root/work-on
export JULIA_DEPOT_PATH=$R/wt/ux1-depot-$SET:$R/.julia-depot JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/ux1-tmp; mkdir -p $H/logs/ablate-$SET; cd $W
export H SET J=$R/wt/ops-julia2/julia P=$R/wt/ux1-tmp/ablate; python3 $H/ablate.py $P
ls $P | sed 's/\.jl$//' | xargs -P 6 -I{} sh -c '$J --startup-file=no --project=. $P/{}.jl > $H/logs/ablate-$SET/{}.log 2>&1'
for f in $H/logs/ablate-$SET/*.log; do printf '%-32s %s\n' $(basename $f .log) "$(grep -a -m1 '^VERDICT\|^ERROR' $f)"; done | tee $H/logs/ablate-$SET.txt
