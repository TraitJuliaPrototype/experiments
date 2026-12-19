#!/bin/bash
# W-194 (E-620): E-566's program csvdf (W-191) as a trimmed build on the forks (forks/env_forks, the workspace's
# TraitWorld) on a julia tree (JT, default wt/w194-julia), in a depot of its own (wt/w194-depot-csvdf), with the
# closed build's report and the queue's report of named instances; the verifier's errors in the summary line.
# The binary run on forks/data/people.csv against the program run in a session.
#     tools-local/onnode.sh -c 8 -m 32G -t 1:00:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
IMPL=$R/experiments/implementation
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=0 JULIA_CLOSED_BUILD_REPORT=1 JULIA_NAMED_INSTANCES_REPORT=1
label=$1; T=${JT:-wt/w194-julia}; O=$R/wt/w194-scratch/out; mkdir -p $O $H/logs/build
NAME=w194-$label-csvdf JULIA_TREE=$T DEPOT=$R/wt/w194-depot-csvdf LOGDIR=$H/logs/build OUTDIR=$O PKGS="CSV DataFrames" \
  bash "$IMPL/w166/build_c.sh" ../../e566/prog/csvdf "$R/forks/env_forks" > "$H/logs/build/w194-$label-csvdf.stdout" 2>&1
f=$H/logs/build/w166c-w194-$label-csvdf.build.log
L=$H/logs/csvdf-$label.log
{ echo "# csvdf $label $(date -Is) $(hostname) | $T $(git -C $R/$T log -1 --format=%h)"
  python3 "$IMPL/w135/summarize.py" "$f" | head -1 | sed 's|.*/||'
  grep -E "^(object|link):|^closed build:|instances [0-9]+, with code" "$f"
  grep -E "^named instances:" "$f" | awk '{n+=$3; f+=$5; l+=$8} END {print "named instances (summed over the queues): " n+0 ", followed " f+0 ", left unresolved " l+0}'
  grep -c "^  left:" "$f" | sed 's/^/left lines: /'
  if [ -x $O/w166c-w194-$label-csvdf ]; then
    b=$(cd $R/forks && timeout 120 $O/w166c-w194-$label-csvdf $R/forks/data/people.csv 2>&1); echo "binary exit $?"
    s=$(cd $R/forks && JULIA_DEPOT_PATH=$R/wt/w194-depot-csvdf:$R/.julia-depot: timeout 600 $R/$T/julia --startup-file=no --project=$R/forks/env_forks -e "include(\"$IMPL/e566/prog/csvdf.jl\"); exit(main([\"$R/forks/data/people.csv\"]))" 2>&1)
    [ "$b" = "$s" ] && echo "output equal to the session's" || { echo "output differs"; echo "$b" | head -5; echo "--"; echo "$s" | head -5; }
    rm -f $O/w166c-w194-$label-csvdf
  fi
} > $L 2>&1
cat $L
