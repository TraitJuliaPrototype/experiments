#!/bin/bash
# w352-review: one program of prog/ over its ways on one julia tree, each way in a process of its own.
#     tools-local/onnode.sh -c 4 -m 24G -t 0:45:00 -- bash <this> <label> <julia tree> <library tree> <program> <threads> <way> ...
# Log: logs/<program>-<label>.log
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; P=$4; TH=$5; shift 5; J=$T/julia
DEP=$R/wt/w352r-depot/$label; PK=$DEP/pkgs; mkdir -p $PK $H/logs
export JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_LOAD_PATH=$PK:@stdlib
ln -sfn $LIB $PK/TraitWorld; ln -sfn $H/prog/pkgs/RP $PK/RP; ln -sfn $H/prog/pkgs/RQ $PK/RQ
L=$H/logs/$P-$label.log
echo "# $P $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null) library ${LIB#$R/} $(git -C $LIB log -1 --format=%h) threads $TH" > $L
nice -n 10 $J --startup-file=no -e 'using RP' >> $L 2>&1
for w in "$@"; do
  s=$(date +%s)
  timeout -k 5 ${LIMIT:-300} nice -n 10 $J -t $TH --startup-file=no $H/prog/$P.jl $w > $DEP/out-$P-$w 2>&1; rc=$?
  grep -vE '^\s*(\[[0-9]+\]|@ )|^Stacktrace' $DEP/out-$P-$w | head -${LINES_MAX:-14} | cut -c1-700 >> $L
  echo "  exit $rc ($w, $(( $(date +%s) - s )) s)" >> $L
done
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
