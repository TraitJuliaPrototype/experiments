#!/bin/bash
# w316-review (E-682): where the trimmed binaries of the fix differ in size from `next`'s. Builds the demonstrators'
# programs as the oracle's mbuilds do (../w166/build_c.sh, the demo environment ../w156/env_demo), keeps each binary, and
# writes its sections' sizes (`size -A`) and its symbols with their sizes (`nm -S`), for a diff by symbol.
#     tools-local/onnode.sh -c 4 -m 32G -t 1:30:00 -- bash <this> <label> <julia tree> [app ...]
# Depot: wt/w316r-depot/sizes-<label> (its images written by the build's Julia first). Binaries: wt/w316r-depot/bins-<label>.
# Logs: logs/sizes/<label>-<app>.{size,nm.gz}, logs/sizes/w166c-r-<label>-<app>.build.log, logs/sizes-<label>.log.
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; tree=$2; shift 2
DEP=$R/wt/w316r-depot/sizes-$label; O=$R/wt/w316r-depot/bins-$label; LD=$H/logs/sizes; mkdir -p $DEP $O $LD
L=$H/logs/sizes-$label.log
echo "# sizes $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $tree built $($R/$tree/julia --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null)" >> $L
for app in ${@:-report plot}; do
  JULIA_TREE=$tree DEPOT=$DEP NAME=r-$label-$app LOGDIR=$LD OUTDIR=$O bash $R/experiments/implementation/w166/build_c.sh $app > /dev/null 2>&1
  b=$O/w166c-r-$label-$app
  echo "$app: errors $(grep -c '^Error #' $LD/w166c-r-$label-$app.build.log); $(grep -E '^(images|from source|object|link):' $LD/w166c-r-$label-$app.build.log | tr '\n' ' ')" >> $L
  if [ -x $b ]; then
    size -A $b > $LD/$label-$app.size
    nm -S --size-sort -t d $b | gzip > $LD/$label-$app.nm.gz
    echo "$app: $(stat -c %s $b) bytes; .text $(awk '$1==".text"{print $2}' $LD/$label-$app.size); .rodata $(awk '$1==".rodata"{print $2}' $LD/$label-$app.size); .data $(awk '$1==".data"{print $2}' $LD/$label-$app.size); symbols $(zcat $LD/$label-$app.nm.gz | wc -l)" >> $L
  fi
done
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
