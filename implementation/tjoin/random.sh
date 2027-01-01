#!/bin/bash
# The random programs of `edge`, `drops`, `late` and `cycle`, unchanged, on an arm (a directory of links with a `common.sh` of this stage): logs/random/<stage>/. They ask for stale code and for code that ends for nothing.
#   A=base|tjoin tools-local/onnode.sh -c 40 -m 190G -t 3:00:00 -- bash <this> [test …]
source "$(dirname "$0")/common.sh"; E=$H; I=$H/..; O=$S/random-$A-${SLURM_JOB_ID:-0}; mkdir -p $O/tmp
for d in edge drops late cycle; do mkdir -p $O/$d $E/logs/random/$d; for f in $(cd $I/$d; ls); do [ $f = logs ] || [ $f = common.sh ] || ln -sfn $(realpath $I/$d/$f) $O/$d/$f; done; ln -sfn $E/logs/random/$d $O/$d/logs
  echo "source $E/common.sh; H=$O/$d; I=$I; export TMPDIR=$O/tmp JULIA_SESSION_STORE=0 JULIA_LOAD_PATH='@:@stdlib'" > $O/$d/common.sh; [ $d = drops ] && echo 'J="$JT/julia --startup-file=no --project=$LIB"' >> $O/$d/common.sh; done
for t in ${*:-edge-rand edge-randimg drops-rand drops-randimg late cyc}; do echo "== $t $(date +%T)"; case $t in
  edge-rand) bash $O/edge/rand.sh 200 ;; edge-randimg) bash $O/edge/randimg.sh 60 ;; drops-rand) bash $O/drops/rand.sh ;; drops-randimg) bash $O/drops/randimg.sh ;; late) bash $O/late/late.sh 200 30 ;; cyc) bash $O/cycle/cyc.sh 200 ;; esac; done
echo "done $(date +%T)"; rm -rf $O
