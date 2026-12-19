#!/bin/bash
# FT-A3 step (c)'s preconditions (fc1), E-604: the comparison set with the record's shadow log on (fta3b's shadow.jl, its cases), each
# case in a fresh process, one thread, with TraitWorld 96a41bb (wt/fc1-tw96: the last library with reader 12's shadow,
# the session walk against the record's query). Each case's log in logs/shadow-<case>-<label>.log (the readers' lines)
# and logs/run-<case>-<label>.log (the run, the totals). JT names the julia tree (default wt/fc1-julia; the base:
# JT=julia-next), DEPOT the depot (one per julia tree).
#     DEPOT=wt/fc1-depot-sh JT=wt/fc1-julia tools-local/onnode.sh -c 4 -m 48G -t 1:00:00 -- bash <this> <label> [cprows session rows tablecore odecore]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
label=$1; shift
# (SESSION_ALL=1: the session records every frame, JULIA_RECORD_SESSION, so reader 1 compares plain session code too)
[ "${SESSION_ALL:-0}" = 1 ] && export JULIA_RECORD_SESSION=1
JT=${JT:-wt/fc1-julia}; J=$R/$JT/julia
export JULIA_DEPOT_PATH=$R/${DEPOT:-wt/fc1-depot-sh}:$R/.julia-depot:
echo "# shadow $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $JT $(git -C $R/$JT log -1 --format=%h)$(git -C $R/$JT diff --quiet || echo +dirty) TraitWorld $(git -C $R/$( [ "${ENVS:-}" = 929 ] && echo TraitWorld || echo wt/fc1-tw96) log -1 --format=%h) depot ${DEPOT:-wt/fc1-depot-sh} session-records ${JULIA_RECORD_SESSION:-0}"
for c in ${@:-cprows session rows tablecore odecore}; do
  # (ENVS=929: TraitWorld unified 929d206, the workspace's, for readers 1 and 4; else 96a41bb as E-604 ran it)
  env=$H/env${ENVS:-}; [ $c = odecore ] && env=$H/env${ENVS:-}-odecore
  export JULIA_RECORD_SHADOW=$H/logs/shadow-$c-$label.log; : > $JULIA_RECORD_SHADOW
  t0=$(date +%s)
  nice -n 10 $J -t1 --startup-file=no --project=$env $H/../fta3b/shadow.jl $c > $H/logs/run-$c-$label.log 2>&1
  echo "$c: exit $? ($(( $(date +%s) - t0 )) s) $(grep -c . $JULIA_RECORD_SHADOW) shadow lines"
done
