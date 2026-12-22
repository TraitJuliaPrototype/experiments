#!/bin/bash
# tools-local/onnode.sh -c 4 -t 30:00 -m 24G -- bash wt/ne8l-exp/implementation/ne8-locate/warm.sh <label> <trial>…   (tree wt/${TW:-ne8l-tw})
H0=$(cd "$(dirname "$0")" && pwd); R0=$(cd "$H0/../../../.." && pwd); T=${TW:-ne8l-tw}
export LIB=$R0/wt/$T DEPOT=$R0/wt/ne8l-depot-arms-$T; source $H0/common.sh; label=$1; shift
P=$H0/tmp-warm-$T; mkdir -p $P; cp $H/env/Project.toml $P/; sed "s#wt/ne8l-tw\"#wt/$T\"#" $H/env/Manifest.toml > $P/Manifest.toml
unset JULIA_TW_PACKAGE_CHECK; $J --project=$P -e 'using TraitWorld; Base.compilecache(Base.identify_package("ODECore"))' > /dev/null 2>&1   # (an image no check wrote: finding 384)
for a in "$@"; do { header; FTA2_TRIAL=$a $J --project=$P $H/warm.jl $H/logs/warm-$T-$a-$label; } > $H/logs/warm-$T-$a-$label.log 2>&1
for s in warm coldtables; do python3 $H/classify.py $H/logs/warm-$T-$a-$label-$s.samples >> $H/logs/warm-$T-$a-$label.log; done; done
rm -rf $P
