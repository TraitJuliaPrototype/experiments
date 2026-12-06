#!/bin/bash
# E-564: the sessions on the head, in one table (the registry row: writeup/record/experiments.md, G-3).
#     run.sh <part> [runs]      run on a compute node: tools-local/onnode.sh -c 8 -t 2:00:00 -- experiments/implementation/e564/run.sh all
# parts:
#   session   the REPL session (forks/scripts/session.jl, forks/scripts/measure_session.sh): pandas, plain Julia (vanilla v1.13.2,
#             upstream's packages), upstream by facts under `all` with the store off, the trait forks (product setting);
#             one warm-up run per setting, then <runs> (default 5)
#   store-up  upstream under `all` with the store (e555/run.sh, a fresh depot): precompile, first (empty store), again x3, off x3
#   store-fk  the same for the trait forks (env_forks) under `all`
#   loads     the nine unrelated loads (w159/rows/g1_loads.sh): settings H (the head) and V (vanilla), 2 runs and a warm-up
#   all       every part, in this order
# Logs: logs/<part>.log, logs/store-up/, logs/store-fk/, w159/logs/g1-loads-e564{h,v}.log.
set -u
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1
PATCHED=${PATCHED:-$R/julia-next/julia}; STOCK=${STOCK:-$R/julia-vanilla/julia}; PYENV=${PYENV:-$R/.venvs/pandas}
PART=$1; RUNS=${2:-5}; mkdir -p "$H/logs"
# threads: env.sh sets 4; the sessions of E-550 ran with one. TAG names the logs (the first run, 4 threads: TAG=-t4)
export JULIA_NUM_THREADS=${THREADS:-1}; TAG=${TAG:-}
rev() { git -C "$R/$1" rev-parse --short=10 HEAD; }
hdr() { echo "# E-564 $1: next $(rev julia-next), vanilla $(rev julia-vanilla), TraitWorld $(rev TraitWorld), forks $(rev forks); $(date -Iseconds); $(hostname); load $(cut -d' ' -f1 /proc/loadavg); threads $JULIA_NUM_THREADS; cores $(taskset -c -p $$ | sed 's/.*: //')"; }
session() {
    local L=$H/logs/session$TAG.log
    { hdr session; cd "$R/forks"
      export JULIA_LOCK=$H/logs/.lock JULIA_GATE=$H/logs/.gate STOCK PATCHED PYENV JULIA_SESSION_STORE=0
      bash scripts/measure_session.sh 1 "py up-stock up-all fk-patched" | sed 's/^/warm-up /'
      bash scripts/measure_session.sh "$RUNS" "py up-stock up-all fk-patched"
    } > "$L" 2>&1
    (cd "$R/forks" && grep -v '^#\|^warm-up' "$L" | MAXLOAD=1000 python3 scripts/summarize.py) >> "$L" 2>&1
    tail -30 "$L"
}
store() {   # $1 label, $2 environment
    local D=$R/.julia-depot/agent-depots/e564-$1 L=$H/logs/store-$1$TAG
    rm -rf "$D"; mkdir -p "$L"
    export E555_DEPOT=$D E555_PROJECT=$2 E555_LOGS=$L
    { hdr "store-$1 ($2)"; } > "$L/header.log"
    for a in precompile first; do bash "$R/experiments/implementation/e555/run.sh" $a; done
    bash "$R/experiments/implementation/e555/run.sh" again 3
    bash "$R/experiments/implementation/e555/run.sh" off 3
    bash "$R/experiments/implementation/e555/run.sh" info
}
loads() {
    bash "$R/experiments/implementation/w159/prepare.sh" H up facts forks; bash "$R/experiments/implementation/w159/prepare.sh" V up
    (cd "$R/experiments/implementation/w159/rows" && SETTINGS="H" ALLOW_BINARY_MISMATCH="${ALLOW_BINARY_MISMATCH:-}" bash g1_loads.sh e564h 2
     SETTINGS="V" ENVS="up" bash g1_loads.sh e564v 2)
}
case $PART in
session) session ;;
store-up) store up env_upstream ;;
store-fk) store fk env_forks ;;
loads) loads ;;
all) session; store up env_upstream; store fk env_forks; loads ;;
*) echo "unknown part $PART"; exit 2 ;;
esac
