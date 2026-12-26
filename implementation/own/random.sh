#!/bin/bash
# the random programs of `edge`, `drops` and `late` on this stage's trees, unchanged (a directory of links with a `common.sh` of this stage): logs/random/.
#   tools-local/onnode.sh -c 32 -m 160G -t 3:00:00 -- bash <this> [test …]
source "$(dirname "$0")/common.sh"; E=$H; O=$S/random; mkdir -p $O
for d in edge drops late; do mkdir -p $O/$d $E/logs/random/$d; for f in $(cd $I/$d; ls); do [ $f = logs ] || [ $f = common.sh ] || ln -sfn $(realpath $I/$d/$f) $O/$d/$f; done; ln -sfn $E/logs/random/$d $O/$d/logs
  echo "source $E/common.sh; H=$O/$d; I=$I" > $O/$d/common.sh; [ $d = drops ] && echo 'J="$JT/julia --startup-file=no --project=$LIB"' >> $O/$d/common.sh; done
for t in ${*:-edge-rand edge-randimg drops-rand drops-randimg late}; do echo "== $t"; case $t in
  edge-rand) bash $O/edge/rand.sh 200 ;; edge-randimg) bash $O/edge/randimg.sh 60 ;; drops-rand) bash $O/drops/rand.sh ;; drops-randimg) bash $O/drops/randimg.sh ;; late) bash $O/late/late.sh 200 30 ;; esac; done
rm -rf $O $S/tmp/rand-* $S/tmp/img-* $S/tmp/late-*
