#!/bin/bash
# ne8b-review (E-767): reach420.jl, each case in a process of its own, six at a time, two minutes each
source "$(dirname "$0")/common.sh"; o=$H/logs/reach420.log; E=$DB/run-$ARM; T=$DB/tmp-reach; mkdir -p $T; header > $o
ks=$(grep -o '^ "[a-zA-Z]*" =>' $H/reach420.jl | tr -d ' "=>')
for k in $ks; do echo $k; done | xargs -P 6 -I{} bash -c "timeout 150 $J --project=$E $H/reach420.jl {} > $T/{}.out 2>&1; echo \"exit \$?\" >> $T/{}.out"
for k in $ks; do grep '^wr \|^union \|^exit [1-9]\|signal\|^ERROR' $T/$k.out | sed "s/^exit/$k: exit/"; done >> $o
