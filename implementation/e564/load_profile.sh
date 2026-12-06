#!/bin/bash
# E-564 (b): where the forks' imports spend their time on the head (the session's imports: 1.58-1.64 s with one thread,
# against E-550's 0.90 s). w121/load_profile.jl in env_forks, product setting, one thread: three timed runs, two profiled
# with the library's classes first (W121_LIBRARY=1). -> logs/load-profile<TAG>.log
set -u
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1
J=${PATCHED:-$R/julia-next/julia}; ENVD=${ENVD:-env_forks}; TAG=${TAG:-}
export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true
L=$H/logs/load-profile$TAG.log
{ echo "# E-564 load profile: next $(git -C "$R/julia-next" rev-parse --short=10 HEAD) (binary $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)')), TraitWorld $(git -C "$R/TraitWorld" rev-parse --short=10 HEAD), forks $(git -C "$R/forks" rev-parse --short=10 HEAD); $ENVD; $(date -Iseconds); $(hostname); load $(cut -d' ' -f1 /proc/loadavg)"
  cd "$R/forks"
  for i in 1 2 3; do nice -n 10 $J --startup-file=no --project=$ENVD "$R/experiments/implementation/w121/load_profile.jl" TraitWorld Tables CSV DataFrames | tr '\n' ' '; echo; done
  echo "== the whole import, timed"
  for i in 1 2 3; do nice -n 10 $J --startup-file=no --project=$ENVD -e 't = @elapsed using CSV, DataFrames, Statistics, Dates; println("import ", round(t, digits=3))'; done
  for i in 1 2; do W121_PROFILE=1 W121_LIBRARY=1 nice -n 10 $J --startup-file=no --project=$ENVD "$R/experiments/implementation/w121/load_profile.jl" TraitWorld Tables CSV DataFrames; echo ==; done
} > "$L" 2>&1
cat "$L"
