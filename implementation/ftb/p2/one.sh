#!/bin/bash
# one.sh <out dir> <tree> <program.jl> <packages> <timed|dump|perf> <run> : one object, one image thread; its line and logs in <out dir>
#     ENVP: the project (default wt/ftb-p2/env), DEPOT: the images' depot. perf: sampled from outside, read by phases.py; dump: dump.jl's
set -eu; ulimit -c 0; O=$1 T=$2 A=$3 P=$4 K=$5 I=$6; R=$PWD; H=$(cd "$(dirname "$0")" && pwd); a=$(basename $A .jl); n=$(basename $T)-$a-$K-$I; X=
export JULIA_DEPOT_PATH=$R/${DEPOT:-wt/ftb-depot-p2-$(basename $T)}:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_IMAGE_THREADS=1 JULIA_IMAGE_TIMINGS=1 P2_PKGS="$P"
[ $K = dump ] && export P2_DUMP=$O/$n.tsv; [ $K = perf ] && X="perf record -o $O/$n.data -F 499 --call-graph fp"
s=$(date +%s.%N); rc=0
$X $R/$T/julia -t1 -J $R/$T/usr/lib/julia/sys.so --startup-file=no --history-file=no --project=${ENVP:-$R/wt/ftb-p2/env} --output-o $O/$n.a --output-incremental=no \
  --strip-ir --strip-metadata --experimental --trim=safe $H/driver.jl $A --output-exe true > $O/$n.log 2>&1 || rc=$?
e=$(date +%s.%N)
awk -v l="$n" -v rc=$rc -v a=$s -v b=$e -v z=$(stat -c %s $O/$n.a 2>/dev/null || echo 0) -v er=$(grep -c '^Error #' $O/$n.log || true) 'BEGIN{printf "%s | exit %s | %.1f s | errors %s | %d bytes\n",l,rc,b-a,er,z}' | tee -a $O/results.txt
[ $K = dump ] && nm -n -S $O/$n.a 2>/dev/null | grep ' [tT] ' > $O/$n.nm
if [ $K = perf ]; then perf script -i $O/$n.data -F tid,time,event,ip,sym,dso 2>/dev/null | python3 $H/phases.py > $O/$n.phases; rm -f $O/$n.data; fi
[ $K = timed ] && [ $I = 1 ] || rm -f $O/$n.a; exit $rc
