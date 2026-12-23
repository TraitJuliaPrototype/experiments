#!/bin/bash
# build.sh <out> <case>... : each case built on the base and on the stage, and run in a session; the binary's output against the session's.
# A case is <program>[:VAR=value,...]; THREADS=<n> among them gives the build's process n threads.
#     tools-local/onnode.sh -c 32 -m 120G -t 1:00:00 -- bash <this> roles roles:ROLES_ORDER=none roles:ROLES_ORDER=before
set -eu; ulimit -c 0; R=$PWD; H=$(cd "$(dirname "$0")" && pwd); W=$R/wt/ftbr-work; out=$1; shift; O=$(mktemp -d); D=$H/logs/$out; mkdir -p $D
export JULIA_DEPOT_PATH=$R/wt/ftbr-depot:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_IMAGE_THREADS=1
one() { # <arm> <tree> <case>
  local arm=$1 T=$R/wt/$2 c=$3 p e k n s rc=0 th=1; p=${c%%:*}; e=${c#"$p"}; e=${e#:}; k=$(echo "$c" | tr ':,= ' '____')-$arm; e=${e//,/ }
  for x in $e; do case $x in THREADS=*) th=${x#*=};; esac; done
  local J=$T/julia L=$T/usr/lib
  env $e timeout 600 $J -t $th --startup-file=no --project=$W/tw-$arm $H/prog/$p.jl > $D/$k.session 2>&1 || echo "exit $?" >> $D/$k.session
  s=$(date +%s)
  env $e JULIA_NUM_THREADS=$th timeout 900 $J -t $th -J $L/julia/sys.so --startup-file=no --history-file=no --project=$W/tw-$arm --output-o $O/$k.a --output-incremental=no \
    --strip-ir --strip-metadata --experimental --trim=safe $T/test/trimming/juliac-buildscript.jl $H/prog/$p.jl --output-exe true > $D/$k.build 2>&1 || rc=$?
  s=$(($(date +%s) - s))
  if [ $rc = 0 ]; then
    f=$($J --startup-file=no $T/usr/share/julia/julia-config.jl --ldflags --ldlibs | tr -d "'")
    cc -o $O/$k -Wl,--whole-archive $O/$k.a -Wl,--no-whole-archive -lm -L$L -L$L/julia -Wl,-rpath,$L -Wl,-rpath,$L/julia $f -ljulia-internal
    env $e timeout 60 $O/$k > $D/$k.binary 2>&1 || echo "exit $?" >> $D/$k.binary
  else echo "(not built, exit $rc)" > $D/$k.binary; fi
  local a b; a=$(grep '^answer' $D/$k.session | head -1 || true); b=$(grep '^answer' $D/$k.binary | head -1 || true)
  [ -n "$b" ] && [ "$a" = "$b" ] && v=same || v=DIFFERENT
  printf '%-44s %-6s %4ss errors %s | %-9s | session: %s | binary: %s\n' "$c" $arm $s "$(grep -cE '^(Verifier e|E)rror #' $D/$k.build || true)" $v "$a" "$(head -c 160 $D/$k.binary | head -1)" >> $O/res
}
echo "# $out $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg)" > $D/summary.txt
N=0; for c in "$@"; do for a in base:s475r-julia2 stage:ftb-julia2; do one ${a%:*} ${a#*:} "$c" & N=$((N+1)); [ $((N % ${JOBS:-30})) = 0 ] && wait; done; done; wait
sort $O/res >> $D/summary.txt; cat $D/summary.txt; rm -rf $O
