#!/bin/bash
# control.sh <julia tree> <label> : E-950, the control of 611's cause. hello's build with and without CONTROL=ask
# (control-driver.jl), three runs each, side by side on one node; the methods the process compiles for itself traced.
#     tools-local/onnode.sh -c 12 -m 48G -t 0:20:00 -- bash <this> wt/s475r-julia2 control
set -eu; ulimit -c 0; R=$PWD; H=$(cd "$(dirname "$0")" && pwd); T=$1; l=$2; J=$R/$T/julia; O=$(mktemp -d); L=$H/logs
export JULIA_DEPOT_PATH=$O/depot:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_IMAGE_THREADS=1 REAL_DRIVER=$R/$T/test/trimming/juliac-buildscript.jl
one() { # <arm> <run>
  local n=$l-$1-$2 s e rc=0; [ $1 = ask ] && export CONTROL=ask || export CONTROL=
  s=$(date +%s.%N)
  $J -t 1 -J $R/$T/usr/lib/julia/sys.so --startup-file=no --history-file=no --trace-compile=$O/$n.trace --trace-compile-timing \
    --output-o $O/$n.a --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $H/control-driver.jl \
    $R/experiments/implementation/w135/apps/hello.jl --output-exe true > $O/$n.out 2>&1 || rc=$?
  e=$(date +%s.%N); grep '^control:' $O/$n.out > $O/$n.res || true
  python3 - $O/$n.trace <<'P' >> $O/$n.res
import re,sys
L=[(float(m[1]),m[2]) for m in (re.match(r'#=\s*([\d.]+) ms =#\s*(.*)',l) for l in open(sys.argv[1])) if m]
g=lambda k:sum(t for t,s in L if k in s)/1000
print("compiled for itself: %d methods, %.1f s; closed_choose %.2f s, verify_typeinf_trim %.2f s"%(len(L),sum(t for t,_ in L)/1000,g('closed_choose'),g('verify_typeinf_trim')))
for t,s in sorted(L,key=lambda x:-x[0])[:4]: print("    %.2f s %s"%(t/1000,s[:200]))
P
  echo "$1 $2: exit $rc, $(awk -v a=$s -v b=$e 'BEGIN{printf "%.1f",b-a}') s, object $(sha256sum $O/$n.a | cut -c1-12) $(stat -c %s $O/$n.a) bytes" >> $O/$n.res
}
{ echo "# $l $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | $T $(git -C $T log -1 --format=%h)"; } > $L/$l.log
for i in 1 2 3; do one plain $i & one ask $i & done; wait
cat $O/$l-*.res >> $L/$l.log; echo "# end load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L/$l.log; cp $O/$l-ask-1.trace $L/; rm -rf $O
