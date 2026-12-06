#!/bin/bash
# E-564 (b): check_profile.jl in env_forks, product setting, one thread -> logs/check-profile<TAG>.log
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); source "$R/env.sh" > /dev/null 2>&1
J=${PATCHED:-$R/julia-next/julia}; export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true
{ echo "# E-564 check profile: binary $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)'), TraitWorld $(git -C "$R/TraitWorld" rev-parse --short=10 HEAD); $(date -Iseconds); $(hostname); load $(cut -d' ' -f1 /proc/loadavg)"
  cd "$R/forks"; nice -n 10 $J --startup-file=no --project=env_forks "$H/check_profile.jl" TraitWorld Tables CSV DataFrames; } > "$H/logs/check-profile${TAG:-}.log" 2>&1
cat "$H/logs/check-profile${TAG:-}.log"
