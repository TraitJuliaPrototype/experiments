#!/bin/bash
# E-553: what a user sees who runs Julia with the setting `all` on packages as they are.
#   run.sh <part> [runs]     parts: start, precompile, session
# start       an empty session's start and peak memory: vanilla (V), the product setting (P), the setting
#             `all` (A); interleaved rounds after a warm-up; and which system image A loaded
# precompile  the first `Pkg.precompile()` of upstream CSV and DataFrames (forks/env_upstream) under `all`:
#             its time, the caches it writes, and that the product setting's caches are untouched
# check       G1 on packages as they are: forks/scripts/session_check.jl with upstream CSV and DataFrames,
#             in the product setting and under `all`: the step digests must be equal
# session     the forks' interactive session with upstream's packages: pandas, plain Julia (vanilla) and
#             the setting `all` (forks/scripts/measure_session.sh: one warm-up run per setting, then <runs>)
# Logs: logs/<part>.log. Environment: PATCHED (default julia-next/julia), STOCK (vanilla's julia),
# PYENV (a Python environment with pandas).
set -u
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1
PATCHED=${PATCHED:-$R/julia-next/julia}; STOCK=${STOCK:-$R/julia-vanilla/julia}
PART=$1; RUNS=${2:-3}; L=$H/logs/$PART.log; mkdir -p "$H/logs"
hdr() { echo "# E-553 $PART: next $(git -C "$R/julia-next" rev-parse --short=10 HEAD), vanilla $(git -C "$R/julia-vanilla" rev-parse --short=10 HEAD); $(date -Iseconds); load $(cut -d' ' -f1 /proc/loadavg)"; }
case $PART in
start)
    { hdr
      for s in V P A; do   # which image each loads
          case $s in V) J=$STOCK; F="";; P) J=$PATCHED; F="";; A) J=$PATCHED; F="--compile-by-facts=all";; esac
          echo "$s image: $($J $F --startup-file=no -e 'print(unsafe_string(Base.JLOptions().image_file), " compile_by_facts=", Base.JLOptions().compile_by_facts)')"
      done
      for r in 0 $(seq "$RUNS"); do
          for s in V P A; do
              case $s in V) J=$STOCK; F="";; P) J=$PATCHED; F="";; A) J=$PATCHED; F="--compile-by-facts=all";; esac
              t=$( { /usr/bin/time -f "%e s %M KB" nice -n 10 $J $F --startup-file=no -e 'nothing' ; } 2>&1 | tail -1)
              [ $r = 0 ] && echo "warm-up $s $t" || echo "round $r $s $t load $(cut -d' ' -f1 /proc/loadavg)"
          done
      done
      echo "A, a trace of what the start compiles:"
      $PATCHED --compile-by-facts=all --startup-file=no --trace-compile=stderr -e 'nothing' 2>&1 | head -20
    } > "$L" 2>&1 ;;
precompile)
    D=${JULIA_DEPOT_PATH%%:*}
    { hdr; echo "depot $D"
      echo "before: compiled/v1.13 $(find "$D/compiled/v1.13" -name '*.ji' 2>/dev/null | wc -l) files, newest $(find "$D/compiled/v1.13" -name '*.ji' -printf '%T@\n' 2>/dev/null | sort -n | tail -1); compiled/v1.13-facts $(find "$D/compiled/v1.13-facts" -name '*.ji' 2>/dev/null | wc -l) files"
      cd "$R/forks"
      /usr/bin/time -f "wall %e s, maxrss %M KB" nice -n 10 $PATCHED --compile-by-facts=all --startup-file=no --project=env_upstream \
          -e 'using Pkg; Pkg.precompile(); @time @eval using CSV, DataFrames; println(pathof(CSV))'
      echo "after: compiled/v1.13 $(find "$D/compiled/v1.13" -name '*.ji' 2>/dev/null | wc -l) files, newest $(find "$D/compiled/v1.13" -name '*.ji' -printf '%T@\n' 2>/dev/null | sort -n | tail -1); compiled/v1.13-facts $(find "$D/compiled/v1.13-facts" -name '*.ji' 2>/dev/null | wc -l) files, $(du -sh "$D/compiled/v1.13-facts" 2>/dev/null | cut -f1)"
      echo "a second load under all, and one in the product setting (each finds its own caches):"
      $PATCHED --compile-by-facts=all --startup-file=no --project=env_upstream -e '@time @eval using CSV, DataFrames'
      $PATCHED --startup-file=no --project=env_upstream -e '@time @eval using CSV, DataFrames'
    } > "$L" 2>&1 ;;
check)
    { hdr; cd "$R/forks"
      export DATA=$PWD/data JULIA_PKG_OFFLINE=true LINES=40 COLUMNS=120
      O=$H/logs/check; mkdir -p "$O"
      nice -n 10 $PATCHED --startup-file=no --project=env_upstream scripts/session_check.jl > "$O/product.txt" 2> "$O/product.err"; echo "product exit $?"
      nice -n 10 $PATCHED --compile-by-facts=all --startup-file=no --project=env_upstream scripts/session_check.jl > "$O/all.txt" 2> "$O/all.err"; echo "all exit $?"
      if [ -s "$O/all.txt" ] && diff "$O/product.txt" "$O/all.txt" > "$O/digest.diff"; then echo "digests equal: $(wc -l < "$O/all.txt") steps"; else echo "digests differ or missing:"; cat "$O/digest.diff"; fi
    } > "$L" 2>&1 ;;
session)
    { hdr; cd "$R/forks"
      LK=$H/logs/.lock; GT=$H/logs/.gate
      JULIA_LOCK=$LK JULIA_GATE=$GT STOCK=$STOCK PATCHED=$PATCHED PYENV=$PYENV bash scripts/measure_session.sh 1 "py up-stock up-all" > /dev/null
      JULIA_LOCK=$LK JULIA_GATE=$GT STOCK=$STOCK PATCHED=$PATCHED PYENV=$PYENV bash scripts/measure_session.sh "$RUNS" "py up-stock up-all"
    } > "$L" 2>&1
    (cd "$R/forks" && grep -v '^#' "$L" | MAXLOAD=1000 python3 scripts/summarize.py) >> "$L" 2>&1 ;;
*) echo "unknown part $PART"; exit 2 ;;
esac
tail -25 "$L"
