#!/bin/bash
# the random tests of stages `drops`, `ends`, `m510` and its review on an arm of this stage: logs/older/.      A=edge tools-local/onnode.sh -c 36 -m 160G -t 3:00:00 -- bash <this> [test …]
# The scripts are theirs, unchanged; only the trees are this stage's (a directory of links, with a `common.sh` that sets them).
source "$(dirname "$0")/common.sh"; E=$H; export A; O=$TMPDIR/older-$A; rm -rf $O; mkdir -p $O $E/logs/older
for d in drops ends m510 m510-review; do mkdir -p $O/$d; for f in $(cd $I/$d; ls); do [ $f = logs ] || [ $f = common.sh ] || ln -s $(realpath $I/$d/$f) $O/$d/$f; done; ln -s $E/logs/older $O/$d/logs
  echo "source $E/common.sh; H=$O/$d; J=\"\$JT/julia --startup-file=no --project=\$LIB\"" > $O/$d/common.sh; done
for t in ${*:-drops-rand drops-randimg fuzz sweep relate m510}; do echo "== $t"; case $t in
  drops-rand) bash $O/drops/rand.sh ;; drops-randimg) bash $O/drops/randimg.sh ;; fuzz) bash $O/ends/fuzz-keep.sh 1 300 ;; sweep) bash $O/ends/sweep.sh ;; relate) bash $O/ends/relate.sh | tail -1 ;; m510) bash $O/ends/oldrand.sh ;; esac; done
