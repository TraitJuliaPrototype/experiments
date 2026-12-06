#!/bin/bash
# E-565 (open issue 268): the session's check of the ODE program with callbacks (w190/odecb/session_check.jl, the
# build's verdict in a session: `fully_typed` at the program's `main`) on a chosen Julia and library.
#     tools-local/onnode.sh -c 4 -t 0:30:00 -- bash experiments/implementation/e565/check.sh <label>
# JL (a julia binary), TW, TDE (trees) choose the setting; the environment is W-134's demo environment with those
# trees (envs/<label>), the depot .julia-depot/agent-depots/i268/<label> stacked before the shared one.
# PROBE=<file.jl> runs another script of this directory instead (same argument). Log: logs/<label>[-probe].log
set -uo pipefail
R=$(cd "$(dirname "$0")/../../.." && pwd); IMPL=$R/experiments/implementation; H=$IMPL/e565
source "$R/env.sh" >/dev/null 2>&1
export JULIA_PKG_OFFLINE=true JULIA_PKG_PRECOMPILE_AUTO=0 JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VERIFY=0
unset JULIA_COMPILE_BY_FACTS JULIA_TW_STRICT JULIA_LOAD_PATH
L=$1; JL=${JL:-$R/julia-next/julia}; TW=${TW:-$R/wt/i268-tw}; TDE=${TDE:-$R/wt/i268-tde}
APP=${APP:-$IMPL/w158/port/apps/ode_cb.jl}
SCRIPT=${PROBE:+$H/$PROBE}; SCRIPT=${SCRIPT:-$IMPL/w190/odecb/session_check.jl}
E=$H/envs/$L; python3 "$IMPL/w159/mkenv.py" "$IMPL/w134/env_demo" "$E" "$R/TraitWorld=$TW" "$R/TraitDifferentialEquations=$TDE" || exit 1
D=$R/.julia-depot/agent-depots/i268/$L; mkdir -p "$D" "$H/logs"
rev() { echo "$(git -C "$1" rev-parse --short=10 HEAD)$([ -z "$(git -C "$1" status --porcelain --untracked-files=no)" ] || echo '*')"; }
LOG=$H/logs/$L${PROBE:+-${PROBE%.jl}}.log
{ echo "# $(date -Is) | julia $("$JL" --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)') ($JL) | TraitWorld $(rev "$TW") | TDE $(rev "$TDE") | $(hostname -s) load $(cut -d' ' -f1-3 /proc/loadavg)"
  JULIA_DEPOT_PATH="$D:$R/.julia-depot:" nice -n 10 timeout -s KILL ${TO:-1800} "$JL" --startup-file=no --history-file=no -t 1 \
    --project="$E" "$SCRIPT" "$APP" 2>&1 | grep -v '^ *$' | cut -c1-${CUT:-600}
  echo "# done $(date -Is)"; } > "$LOG"
cat "$LOG"
