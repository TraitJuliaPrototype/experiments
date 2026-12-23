#!/bin/bash
# plain.sh : question 3. Julia's own trimming programs and prog/dyn.jl (unsafe-warn), no library: build, size, time, output, on vanilla
# v1.13.2 (where its script takes them), the base and the stage.   tools-local/onnode.sh -c 12 -m 60G -t 0:30:00 -- bash <this>
set -u; ulimit -c 0; R=$PWD; H=$(cd "$(dirname "$0")" && pwd); D=$H/logs/plain; mkdir -p $D; O=$(mktemp -d)
export JULIA_DEPOT_PATH=$R/wt/ftbr-depot:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_IMAGE_THREADS=1
one() { local arm=$1 T=$R/$2 p=$3 t=$4 n=$(basename $3 .jl)-$1 rc=0 s e dr f; local J=$T/julia L=$T/usr/lib
  [ $p = dyn.jl ] && f=$H/prog/dyn.jl || f=$T/test/trimming/$p
  dr=$T/test/trimming/juliac-buildscript.jl; [ -f $dr ] || dr=$T/contrib/juliac/juliac-buildscript.jl
  s=$(date +%s.%N)
  $J -t 1 -J $L/julia/sys.so --startup-file=no --history-file=no --output-o $O/$n.a --output-incremental=no --strip-ir --strip-metadata --experimental --trim=$t $dr $f --output-exe true > $D/$n.build 2>&1 || rc=$?
  e=$(date +%s.%N)
  cfg=$T/usr/share/julia/julia-config.jl; [ -f $cfg ] || cfg=$T/contrib/julia-config.jl
  [ $rc = 0 ] && cc -o $O/$n -Wl,--whole-archive $O/$n.a -Wl,--no-whole-archive -lm -L$L -L$L/julia -Wl,-rpath,$L -Wl,-rpath,$L/julia $($J --startup-file=no $cfg --ldflags --ldlibs | tr -d "'") -ljulia-internal >> $D/$n.build 2>&1
  [ -x $O/$n ] && { timeout 60 $O/$n a b > $D/$n.binary 2>&1; echo "exit $?" >> $D/$n.binary; }
  echo "$p $arm: exit $rc, $(awk -v a=$s -v b=$e 'BEGIN{printf "%.1f",b-a}') s, object $(stat -c %s $O/$n.a 2>/dev/null) bytes, output $(sha256sum < $D/$n.binary | cut -c1-12) $(head -1 $D/$n.binary | cut -c1-120)" >> $O/res; }
for a in vanilla:julia-vanilla base:wt/s475r-julia2 stage:wt/ftb-julia2; do for p in hello.jl:safe trimmability.jl:safe dyn.jl:unsafe-warn; do one ${a%:*} ${a#*:} ${p%:*} ${p#*:} & done; done; wait
sort $O/res | tee $D/summary.txt; rm -rf $O
