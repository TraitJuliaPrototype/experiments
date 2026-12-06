#!/bin/bash
#     tools-local/onnode.sh -c 4 -t 00:20:00 -- bash experiments/implementation/w190/odecb/session_check.sh -> session_check.log
source "$(cd "$(dirname "$0")/../../w159" && pwd)/lib.sh"
H=$IMPL/w190/odecb; E=$(envfor H "$IMPL/w134/env_demo" demo) || exit 1
{ echo "# $(date -Is) | julia-next $(rev $R/julia-next) TraitWorld $(rev $R/TraitWorld) TDE $(rev $R/TraitDifferentialEquations) | $(hostname) load $(load)"
  VERIFY=0 PATCH=${PATCH:-} jl H --project="$E" "$H/${PROBE:-session_check}.jl" "$IMPL/w158/port/apps/ode_cb.jl" 2>&1 | cut -c1-400; } > "$H/${PROBE:-session_check}.log"
