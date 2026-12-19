#!/bin/bash
# w197-review: sysimg.sh with the processes started from the image at --compile=min (a .ji image has no native code: a
# process started from it at the default setting compiles all it runs). The library in a system image. A process writes a system image without native code (`--output-ji`,
# `--output-incremental=no`) with the library loaded from its package image and a member checked (prog/sysbuild.jl);
# then a session starts from that image, and a process started from it writes an output (prog/sysafter.jl, which ends
# that process before it writes). What each has of the library's state: `sysimg:` lines.
#     tools-local/onnode.sh -c 4 -m 16G -t 0:40:00 -- bash <this> <label> <julia tree> <library tree>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; J=$T/julia
D0=$R/wt/w197-review-depot/sys-$label; mkdir -p $D0
export JULIA_DEPOT_PATH=$D0:$R/.julia-depot: JULIA_PKG_OFFLINE=true
L=$H/logs/sysimg2-$label.log; D=$(mktemp -d)
echo "# sysimg $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} built $($J --startup-file=no -e "print(Base.GIT_VERSION_INFO.commit_short)" 2>/dev/null) library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)" > $L
nice -n 10 $J -t 1 -J $T/usr/lib/julia/sys.so --startup-file=no --project=$LIB -e 'Base.Precompilation.precompilepkgs(["TraitWorld"])' > $D/images.log 2>&1
echo "images: exit $?" >> $L
s=$(date +%s)
nice -n 10 timeout -s KILL 900 $J -t 1 -J $T/usr/lib/julia/sys.so --startup-file=no --history-file=no --project=$LIB \
  --output-ji $D/tw.ji --output-incremental=no \
  -e 'Sys.__init__(); Base.init_depot_path(); Base.init_load_path(); Base.init_active_project(); include(ARGS[1])' $H/prog/sysbuild.jl > $D/build.log 2>&1
echo "system image (.ji): exit $? after $(( $(date +%s) - s )) s, $(stat -c %s $D/tw.ji 2>/dev/null) bytes" >> $L
grep -E '^sysimg:|rror' $D/build.log | head -20 | cut -c1-300 >> $L
if [ -f $D/tw.ji ]; then
  s=$(date +%s)
  nice -n 10 timeout -s KILL 900 $J -t 1 -J $D/tw.ji --compile=min --startup-file=no --history-file=no --project=$LIB $H/prog/sysafter.jl > $D/session.log 2>&1
  echo "session from the image: exit $? after $(( $(date +%s) - s )) s" >> $L
  grep -E '^sysimg:|rror' $D/session.log | head -20 | cut -c1-300 >> $L
  s=$(date +%s)
  SYSAFTER_EXIT=1 nice -n 10 timeout -s KILL 900 $J -t 1 -J $D/tw.ji --compile=min --startup-file=no --history-file=no --project=$LIB \
    --output-o $D/y.o --output-incremental=no \
    -e 'Sys.__init__(); Base.init_depot_path(); Base.init_load_path(); Base.init_active_project(); include(ARGS[1])' $H/prog/sysafter.jl > $D/out.log 2>&1
  echo "output process from the image: exit $? after $(( $(date +%s) - s )) s" >> $L
  grep -E '^sysimg:|rror' $D/out.log | head -20 | cut -c1-300 >> $L
fi
cp $D/build.log $H/logs/sysimg2-$label-build.out 2>/dev/null; cp $D/session.log $H/logs/sysimg2-$label-session.out 2>/dev/null; cp $D/out.log $H/logs/sysimg2-$label-output.out 2>/dev/null
rm -rf $D
echo "# end $(date -Is)" >> $L
cat $L
