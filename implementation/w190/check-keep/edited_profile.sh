#!/bin/bash
# E-562's follow-up: edited_profile.jl on the ODE program (and the table's), setting H -> edited_profile.log
#     tools-local/onnode.sh -c 4 -t 00:20:00 -- bash experiments/implementation/w190/check-keep/edited_profile.sh
source "$(cd "$(dirname "$0")/../../w159" && pwd)/lib.sh"
H=$IMPL/w190/check-keep; E=$(envfor H "$IMPL/w134/env_demo" demo) || exit 1
{ echo "# $(date -Is) | julia-next $(rev $R/julia-next) TraitWorld $(rev $R/TraitWorld) | $(hostname) load $(load)"
  VERIFY=0 ODE_PLAIN=0 jl H --project="$E" "$H/edited_profile.jl" "$IMPL/w135/apps/ode.jl" 2>&1 | cut -c1-260; } > "$H/edited_profile.log"
