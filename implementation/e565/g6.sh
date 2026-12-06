#!/bin/bash
# E-565: W-159's build of the demonstrators' programs as trimmed binaries (w159/rows/g6_builds.sh, unchanged) for a
# setting I of this experiment: Julia I_JULIA (default the fix's worktree wt/i268-julia), the library and the ODE
# port from worktrees, the other demonstrators' trees as they are; its own depot (agent-depots/i268/I), environment
# (w159/envs/I) and logs (e565/logs/g6-builds-<label>.log, g6-<label>/).
#     tools-local/onnode.sh -c 8 -t 1:00:00 -- bash experiments/implementation/e565/g6.sh <label>
R=$(cd "$(dirname "$0")/../../.." && pwd)
export I_JULIA=${I_JULIA:-wt/i268-julia} I_TW=${I_TW:-wt/i268-tw} I_TDE=${I_TDE:-wt/i268-tde} I_TM=TraitMakie I_TT=TraitTables \
  I_TC=TraitCSV I_TR=TraitReport I_FORKS=forks I_ND=ndport/pkgs/NetworkDynamics-unified
export SETTINGS=I W159_DEPOTS=$R/.julia-depot/agent-depots/i268 W159_LOGS=$R/experiments/implementation/e565/logs
export ALLOW_BINARY_MISMATCH=${ALLOW_BINARY_MISMATCH:-I}
cd "$R/experiments/implementation/w159/rows" && bash g6_builds.sh "$@"
