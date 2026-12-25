#!/bin/bash
# many.sh [entries] [sessions]: many.jl over the ports and over comp's packages, in sessions one after another from an empty store.   (comp's project: after ../comp/run.sh)
KH=$(cd "$(dirname "$0")" && pwd); N=${1:-150}; SESSIONS=${2:-3}
run() { local d=$1; shift; rm -rf $d/compiled/v1.13/checks; for i in $(seq $SESSIONS); do echo "== $W, session $i"; "$@" $KH/many.jl $W $N $i 2>&1 | grep -v "^\[ Info"
  for k in $(seq 600); do ls $d/compiled/v1.13/checks/writer.p* > /dev/null 2>&1 || break; sleep 0.5; done; done; tail -3 $d/compiled/v1.13/checks/writer.log; }
[ "${ONLY:-ports}" = ports ] && ( source $KH/env.sh; head_of; D=$R/wt/keep-depot-many; export DEPOT=$D:$R/wt/keep-depot:$R/.julia-depot; W=ports; run $D bash $KH/j.sh )
( export LIB=/p/projects/coen/julia-trait-bound/wt/keep-tw JT=/p/projects/coen/julia-trait-bound/wt/keep-julia WORK=/p/projects/coen/julia-trait-bound/wt/keep-comp-work DB=/p/projects/coen/julia-trait-bound/wt/keep-comp-depot LOGS=${TMPDIR:-/tmp}
  source $KH/../comp/common.sh; arm typed; export JULIA_SESSION_STORE=1; W=comp; run ${JULIA_DEPOT_PATH%%:*} $J --project=$PROJ )
