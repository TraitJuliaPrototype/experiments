#!/bin/bash
# the random tests of `edge` and of `drops` on an arm, unchanged but for the trees (a directory of links with a `common.sh` of this stage): logs/random/.
#   A=base|late tools-local/onnode.sh -c 32 -m 160G -t 3:00:00 -- bash <this> [test …]
source "$(dirname "$0")/common.sh"; E=$H; export A; O=$TMPDIR/random-$A; S=; [ "$A" = late ] || S=-$A; mkdir -p $O $E/logs/random$S
for d in edge drops; do mkdir -p $O/$d $E/logs/random$S/$d; for f in $(cd $I/$d; ls); do [ $f = logs ] || [ $f = common.sh ] || ln -sfn $(realpath $I/$d/$f) $O/$d/$f; done; ln -sfn $E/logs/random$S/$d $O/$d/logs
  if [ $d = edge ]; then echo "source $E/common.sh; H=$O/$d" > $O/$d/common.sh; else echo "source $E/common.sh; H=$O/$d; J=\"\$JT/julia --startup-file=no --project=\$LIB\"" > $O/$d/common.sh; fi; done
for t in ${*:-edge-rand edge-randimg drops-rand drops-randimg}; do echo "== $t"; case $t in
  edge-rand) bash $O/edge/rand.sh 200 ;; edge-randimg) bash $O/edge/randimg.sh 60 ;; drops-rand) bash $O/drops/rand.sh ;; drops-randimg) bash $O/drops/randimg.sh ;; esac; done
