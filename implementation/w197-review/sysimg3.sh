#!/bin/bash
# w197-review: the library in a system image with native code (sysimg.sh's .ji has none, and a process started from it
# compiles all it runs: past 900 s). A process writes a system image (`--output-o`, `--output-incremental=no`) with the
# library loaded from its package image and a member used at its top level (prog/sysbuild.jl); it is linked as Julia
# links its own; a session starts from it, and a process started from it writes an output (prog/sysafter.jl, which ends
# that process before it writes). What each has of the library's state: `sysimg:` lines.
#     tools-local/onnode.sh -c 8 -m 32G -t 1:00:00 -- bash <this> <label> <julia tree> <library tree>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; J=$T/julia; LD=$T/usr/lib
D0=$R/wt/w197-review-depot/sys-$label; mkdir -p $D0
export JULIA_DEPOT_PATH=$D0:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_IMAGE_THREADS=${SLURM_CPUS_PER_TASK:-4}
L=$H/logs/sysimg3-$label.log; D=$R/wt/w197-review-sysimg3-$label; rm -rf $D; mkdir -p $D
echo "# sysimg3 $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} built $($J --startup-file=no -e "print(Base.GIT_VERSION_INFO.commit_short)" 2>/dev/null) library ${LIB#$R/} $(git -C $LIB log -1 --format=%h) | JULIA_IMAGE_THREADS=$JULIA_IMAGE_THREADS" > $L
s=$(date +%s)
nice -n 10 timeout -s KILL 1800 $J -t 1 -J $LD/julia/sys.so --startup-file=no --history-file=no --project=$LIB \
  --output-o $D/tw-o.a --output-incremental=no \
  -e 'Sys.__init__(); Base.init_depot_path(); Base.init_load_path(); Base.init_active_project(); include(ARGS[1])' $H/prog/sysbuild.jl > $D/build.log 2>&1
echo "system image (object): exit $? after $(( $(date +%s) - s )) s" >> $L
grep -E '^sysimg:|rror' $D/build.log | head -20 | cut -c1-300 >> $L
cc -shared -fPIC -L$LD/julia -L$LD -o $D/tw.so -Wl,--whole-archive $D/tw-o.a -Wl,--no-whole-archive -ljulia-internal -ljulia >> $L 2>&1
echo "linked: exit $?, $(stat -c %s $D/tw.so 2>/dev/null) bytes" >> $L
if [ -f $D/tw.so ]; then
  s=$(date +%s)
  nice -n 10 timeout -s KILL 600 $J -t 1 -J $D/tw.so --startup-file=no --history-file=no --project=$LIB $H/prog/sysafter.jl > $D/session.log 2>&1
  echo "session from the image: exit $? after $(( $(date +%s) - s )) s" >> $L
  grep -E '^sysimg:|rror' $D/session.log | head -20 | cut -c1-300 >> $L
  s=$(date +%s)
  SYSAFTER_EXIT=1 nice -n 10 timeout -s KILL 600 $J -t 1 -J $D/tw.so --startup-file=no --history-file=no --project=$LIB \
    --output-o $D/y.o --output-incremental=no \
    -e 'Sys.__init__(); Base.init_depot_path(); Base.init_load_path(); Base.init_active_project(); include(ARGS[1])' $H/prog/sysafter.jl > $D/out.log 2>&1
  echo "output process from the image: exit $? after $(( $(date +%s) - s )) s" >> $L
  grep -E '^sysimg:|rror' $D/out.log | head -20 | cut -c1-300 >> $L
fi
for f in build session out; do cp $D/$f.log $H/logs/sysimg3-$label-$f.out 2>/dev/null; done
rm -rf $D
echo "# end $(date -Is)" >> $L
cat $L
