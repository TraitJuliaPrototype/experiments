#!/bin/bash
# E-547 (1), (2), (3): an empty session's start and memory, and the workload (workload.jl), per setting;
# rounds interleaved: each round runs every setting once. One thread. Usage: run.sh <tree> <label> [rounds]
#   V  vanilla v1.13.2
#   P  the tree, product setting, its sys.so
#   A0 the tree, the test bed, sys.so (no image of its own: E-275's case)
#   A1 the tree, the test bed, sysfacts.so (image.sh <tree> sysfacts)
#   C1 the tree, the test bed and the compiler by facts, syscbf.so (image.sh <tree> syscbf cbf); on a tree
#      whose compiler is owner-only (974eab6be7 and later) this is C2
#   C3 as C1, with constructors of the compiler's own types owner-only too: syscbf3.so
#      (E547_OWNER_ONLY_TYPES=1 image.sh <tree> syscbf3 cbf)
# Logs: logs/<label>-start.log, logs/<label>-work.log
set -u
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); T=$(cd "$1" && pwd); L=$2; N=${3:-3}
source "$R/env.sh"; export JULIA_NUM_THREADS=1
D=$T/usr/lib/julia
cfg() {  # $1 = setting: prints the command prefix
  case $1 in
    V)  echo "env $R/julia-vanilla/julia";;
    P)  echo "env $T/julia -J $D/sys.so";;
    A0) echo "env JULIA_COMPILE_BY_FACTS=1 $T/julia -J $D/sys.so";;
    A1) echo "env JULIA_COMPILE_BY_FACTS=1 $T/julia -J $D/sysfacts.so";;
    C1) echo "env JULIA_COMPILE_BY_FACTS=1 JULIA_COMPILER_BY_FACTS=1 $T/julia -J $D/syscbf.so";;
    C3) echo "env JULIA_COMPILE_BY_FACTS=1 JULIA_COMPILER_BY_FACTS=1 E547_OWNER_ONLY_TYPES=1 $T/julia -J $D/syscbf3.so";;
  esac
}
SETS=${SETS:-"V P A0 A1 C1"}
echo "== $(date +%F\ %T) tree $(git -C "$T" rev-parse --short=10 HEAD), settings $SETS, $N rounds, load $(cut -d' ' -f1 /proc/loadavg)" | tee -a "$H/logs/$L-start.log" "$H/logs/$L-work.log"
for r in $(seq 1 "$N"); do
  for s in $SETS; do
    c=$(cfg $s)
    /usr/bin/time -f "$s round $r: wall %e s, maxrss %M KB" nice -n 10 $c --startup-file=no -e 'nothing' 2>&1 | tail -1 >> "$H/logs/$L-start.log"
    { echo "-- $s round $r (load $(cut -d' ' -f1 /proc/loadavg))"; timeout 3600 nice -n 10 $c --startup-file=no "$H/workload.jl" 2>&1 | grep -v "^\s*$"; } >> "$H/logs/$L-work.log"
  done
done
tail -n $((N * $(echo $SETS | wc -w))) "$H/logs/$L-start.log"
