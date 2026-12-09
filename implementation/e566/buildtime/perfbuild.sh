#!/bin/bash
# W-191 build time: one program's trimmed build (as ../build1.sh and ../../w166/build_c.sh do it), its object step
# sampled by `perf` with the JIT's code named (ENABLE_JITPROFILING, a jitdump per process), and the closed build's
# report of each round (JULIA_CLOSED_BUILD_REPORT=1; the tree's `closed_round_report`).
#   perfbuild.sh <program> <label> [tree]     (on a compute node: tools-local/onnode.sh -c 8 -t 2:00:00 -- ...)
# Logs: logs/<label>-<program>.build.log (the build's output, with the rounds), logs/<label>-<program>.stacks.txt (the
# profile, by stacks.py, made in the job: a later rebuild of the tree changes its system image, whose symbols perf
# reads by path); the raw perf data stays in out/ (not committed).
# PERF=0 builds without perf. HZ (default 49) is the sampling rate.
set -u; ulimit -c 0
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../../.." && pwd); source "$R/env.sh" > /dev/null 2>&1
export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=0 JULIA_CLOSED_BUILD_REPORT=1
p=$1; label=$2; T=${3:-wt/w191-prof}; J=$R/$T/julia; proj=$R/forks/env_forks
A=$R/experiments/implementation/w135/apps; app=../../e566/prog/$p; TR=$R/$T/test/trimming
O=$H/out/$label-$p; mkdir -p "$O" "$H/logs"; LOG=$H/logs/$label-$p.build.log
LIB=$($J --startup-file=no -e 'print(joinpath(Sys.BINDIR, "..", "lib"))')
echo "# buildtime $p $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | $T $(git -C $R/$T log -1 --format=%h) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h) forks $(git -C $R/forks log -1 --format=%h 2>/dev/null) perf=${PERF:-1}" > "$LOG"
t0=$(date +%s)
nice -n 10 env JULIA_NUM_PRECOMPILE_TASKS=4 $J -t 1 -J $LIB/julia/sys.so --startup-file=no --history-file=no --project=$proj \
  -e 'Base.Precompilation.precompilepkgs(String.(ARGS); timing = true)' CSV DataFrames > "$O/images.log" 2>&1
echo "images: exit $? after $(( $(date +%s) - t0 )) s" | tee -a "$LOG"
PRE=""
if [ "${PERF:-1}" = 1 ]; then
  export ENABLE_JITPROFILING=1 JITDUMPDIR=$O/jit; mkdir -p "$JITDUMPDIR"
  PRE="perf record -F ${HZ:-49} -g -k 1 -o $O/perf.data --"
fi
start=$(date +%s)
nice -n 10 $PRE $J -t 1 -J $LIB/julia/sys.so --startup-file=no --history-file=no --project=$proj --output-o $O/$p-o.a \
  --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $TR/juliac-buildscript.jl $A/$app.jl \
  --output-exe true >> "$LOG" 2>&1
rc=$?
echo "object: exit $rc after $(( $(date +%s) - start )) s" | tee -a "$LOG"
# the binary: linked as ../../w166/build_c.sh links it, then run on the forks' data (forks/data/people.csv)
if [ $rc -eq 0 ]; then
  CFG="$J --startup-file=no -e include(joinpath(Sys.BINDIR,Base.DATAROOTDIR,\"julia\",\"julia-config.jl\")) --"
  cc -o $O/$p -Wl,--whole-archive $O/$p-o.a -Wl,--no-whole-archive -lm -L$LIB -L$LIB/julia -Wl,-rpath,$LIB \
    -Wl,-rpath,$LIB/julia $($CFG --ldflags --ldlibs) -ljulia-internal >> "$LOG" 2>&1
  echo "link: exit $?, $(stat -c %s $O/$p 2>/dev/null) bytes" | tee -a "$LOG"
  [ -x $O/$p ] && { echo "run: $O/$p $R/forks/data/people.csv"; $O/$p $R/forks/data/people.csv 2>&1 | head -20; \
    echo "run: exit ${PIPESTATUS[0]}"; } >> "$LOG" 2>&1
fi
rm -f $O/$p-o.a
if [ "${PERF:-1}" = 1 ]; then
  perf inject --jit -i $O/perf.data -o $O/perf.jit.data 2> $O/inject.err
  perf script -i $O/perf.jit.data -F time,ip,sym 2>/dev/null | python3 "$H/stacks.py" 60 ${WINDOW:-30} > "$H/logs/$label-$p.stacks.txt"
fi
exit $rc
