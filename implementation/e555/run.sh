#!/bin/bash
# E-555: does the store across sessions (W-178) pay, and what does it cost? The REPL session of E-553
# (forks/scripts/session.jl, upstream CSV and DataFrames as they are) under --compile-by-facts=all, with the store on,
# in a depot of its own stacked before the workspace's. Each run waits for the writer it started.
#     run.sh <arm> [runs]
# arms:
#   precompile  the environment's images under all (store off), and the store cleared
#   first       the session with an empty store, once (it fills the store); then the writer's log
#   again       the session again, <runs> times (each waits for the writer after it)
#   frames      E-554's frames work (CSV read, describe, sort, groupby-combine on another table), <runs> times
#   off         the session with the store off, <runs> times (the control)
#   empty       an empty session's start, the store on and off, <runs> interleaved rounds
#   info        the store's lists and images
# Each session line: "<arm> <i> load <l> | start x | <step> dt | ... | wall w" (forks/scripts/summarize.py reads it),
# with each step's compile time from Julia's counter as "<step>_c dt".
set -u
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1
J=${PATCHED:-$R/julia-next/julia}
DEPOT=${E555_DEPOT:-$R/.julia-depot/agent-depots/e555}; mkdir -p "$DEPOT"
PROJ=${E555_PROJECT:-env_upstream}   # E-556: another environment
export JULIA_DEPOT_PATH=$DEPOT:$R/.julia-depot JULIA_PKG_OFFLINE=true DATA=$R/forks/data LINES=40 COLUMNS=120 TERM=dumb
ARM=$1; RUNS=${2:-3}; L=${E555_LOGS:-$H/logs}; mkdir -p "$L"
S=$L/session_c.jl
sed 's/^_m(s) = println("T ", s, " ", time())$/Base.cumulative_compile_timing(true); _m(s) = println("T ", s, " ", time(), " C ", Base.cumulative_compile_time_ns()[1] \/ 1e9)/' \
    "$R/forks/scripts/session.jl" > "$S"
hdr() { echo "# E-555 $ARM: next $(git -C "$R/julia-next" rev-parse --short=10 HEAD); $(date -Iseconds); load $(cut -d' ' -f1 /proc/loadavg)"; }
marks() {   # the transcript -> one line: each step's wall and compile time
    tr -d '\r' | grep -ao 'T [0-9a-z_]* [0-9.e]* C [0-9.e]*$' | awk -v s="$1" -v e="$2" '
        { n[NR] = $2; t[NR] = $3; c[NR] = $5 }
        END { printf "start %.3f", t[1] - s
              for (i = 2; i <= NR; i++) printf " | %s %.3f | %s_c %.3f", n[i], t[i] - t[i-1], n[i], c[i] - c[i-1]
              printf " | exit %.3f | wall %.3f\n", e - t[NR], e - s }'
}
run_session() {   # $1 label, $2 i, $3 store
    local load s e out=$L/$1-$2.out
    load=$(cut -d' ' -f1 /proc/loadavg)
    s=$(date +%s.%N)
    (cd "$R/forks" && JULIA_SESSION_STORE=$3 nice -n 10 script -qec \
        "$J --compile-by-facts=all --startup-file=no -i --banner=no --project=$PROJ" /dev/null < "$S" > "$out" 2>&1)
    e=$(date +%s.%N)
    echo "$1 $2 load $load | $(marks "$s" "$e" < "$out")"
    [ "$3" = 1 ] && JULIA_SESSION_STORE=0 $J --compile-by-facts=all --startup-file=no -e 'Base.SessionStore.wait() || println("writer still running")'
}
FRAMES='using CSV, DataFrames; t0 = time(); df = CSV.read(ARGS[1], DataFrame); d = describe(df); c = names(df)[1]; s = sort(df, c); g = combine(groupby(df, names(df)[end]), c => sum); println("work ", time() - t0)'
case $ARM in
precompile)
    { hdr; (cd "$R/forks" && JULIA_SESSION_STORE=0 $J --compile-by-facts=all --startup-file=no --project=$PROJ -e 'using Pkg; @time Pkg.precompile(); using CSV, DataFrames, Statistics, Dates, InlineStrings'; du -sh "$DEPOT/compiled/v1.13-facts")
      JULIA_SESSION_STORE=0 $J --compile-by-facts=all --startup-file=no -e 'Base.SessionStore.clear(); Base.SessionStore.info()'; } > "$L/precompile.log" 2>&1 ;;
first) { hdr; run_session first 1 1; cat "$DEPOT/compiled/v1.13-facts/sessionstore/writer.log"; } > "$L/first.log" 2>&1 ;;
again) { hdr; for i in $(seq "$RUNS"); do run_session again "$i" 1; done; } > "$L/again.log" 2>&1 ;;
off) { hdr; for i in $(seq "$RUNS"); do run_session off "$i" 0; done; } > "$L/off.log" 2>&1 ;;
frames)
    { hdr; for i in $(seq "$RUNS"); do
        for st in 0 1; do
          s=$(date +%s.%N)
          w=$(cd "$R/forks" && JULIA_SESSION_STORE=$st nice -n 10 $J --compile-by-facts=all --startup-file=no --project=env_upstream \
                -e "$FRAMES" "$R/experiments/interfaces/App/data/sample.csv" | tail -1)
          e=$(date +%s.%N); echo "frames store=$st $i | $w | wall $(echo "$e - $s" | bc)"
          [ $st = 1 ] && JULIA_SESSION_STORE=0 $J --compile-by-facts=all --startup-file=no -e 'Base.SessionStore.wait()'
        done; done; } > "$L/frames.log" 2>&1 ;;
empty)
    { hdr; for i in 0 $(seq "$RUNS"); do for st in 0 1; do
        t=$( { /usr/bin/time -f "%e s %M KB" env JULIA_SESSION_STORE=$st nice -n 10 $J --compile-by-facts=all --startup-file=no -e nothing; } 2>&1 | tail -1)
        echo "round $i store=$st $t"; done; done; } > "$L/empty.log" 2>&1 ;;
info) { hdr; JULIA_SESSION_STORE=0 $J --compile-by-facts=all --startup-file=no -e 'Base.SessionStore.info()'; } > "$L/info.log" 2>&1 ;;
*) echo "unknown arm $ARM"; exit 2 ;;
esac
tail -15 "$L/$ARM.log"
