#!/bin/bash
# w352b: the probe tables (E-740 to E-744). all.sh <part> ...   on a node of 16 cores:
#     tools-local/onnode.sh -c 16 -m 90G -t 3:00:00 -- bash wt/w352b-exp/implementation/w352b/all.sh p364 p365 p366 p367 first recheck
# BUILDS: the builds compared (default next, w352, fix); S: a suffix of the logs
H=$(cd "$(dirname "$0")" && pwd); S=${S:-}
B=${BUILDS:-next:julia-next w352:wt/w352-julia fix:wt/w352b-julia}
p() { bash $H/probes.sh "$@"; }
for part in "$@"; do case $part in
  p364) K=4 PAR=6 p natural$S "$B" natural 2000 60
        for w in fail pass plain; do K=8 PAR=12 LIMIT=300 LINES=4 p gcblocks$S "$B" gcblocks $w 200; done
        K=6 PAR=12 LIMIT=300 LINES=4 p ocblocks$S "$B" ocblocks 200 ;;
  p365) for w in warm cold; do K=1 PAR=3 LINES=12 GREP='^bits: (warm|cold)' p bits$S "$B" bits $w; done ;;
  p366) for g in 5 50; do K=${KN:-6} PAR=6 TH=2 LIMIT=100 LINES=3 p known$S "$B" known fold 40 $g; done
        K=${KN:-6} PAR=6 TH=2 LIMIT=100 LINES=3 p known$S "$B" known func 40 5 ;;
  p367) for T in 0 -1 1 2 4; do K=3 PAR=3 TH=$((${T#-}+1)) LIMIT=60 GREP='^pass: .*median|signal|rror:' p pass$S "$B" pass $T 40; done
        K=3 PAR=3 TH=4 LIMIT=60 p threads$S "$B" threads refail 3 15 ;;
  first) for w in fail pass; do for d in 0 3000 20000; do K=4 PAR=4 TH=3 LIMIT=100 LINES=3 p first$S "$B" first $w 40 2 $d; done; done
        for w in shared func; do K=4 PAR=4 TH=4 LIMIT=60 LINES=3 p threads$S "$B" threads $w 3 25; done ;;
  recheck) K=2 PAR=6 LINES=9 p recheck$S "$B" recheck seq; K=3 PAR=3 TH=4 LINES=9 LIMIT=120 p recheck$S "$B" recheck par ;;
  const) for w in func block; do for d in 0 3000; do K=${KN:-6} PAR=6 TH=3 LIMIT=100 LINES=3 p constcall$S "$B" constcall $w 40 $d; done; done ;;
  rule) for w in call pre task; do K=1 TH=2 p left3$S "$B" left3 $w; done; K=1 p refl$S "$B" refl; K=1 LINES=9 p late$S "$B" late
        for w in "again 30 20" "first 30 20" "again 30 20 valid"; do K=9 PAR=5 TH=3 LIMIT=200 LINES=1 p asked$S "$B" asked $w; done ;;
  shared6) K=8 PAR=3 TH=7 LIMIT=100 LINES=3 p threads$S "$B" threads shared 6 25 ;;
  c201) K=3 PAR=1 p c201$S "$B" c201 ;;
  intr) K=4 PAR=4 TH=2 LIMIT=120 LINES=6 GREP="^intr|signal|rror:" p intr$S "$B" intr 20 150 ;;
  paths) # the review's ways (E-711, E-712), on the fix alone; compared line by line with the review's logs of w352
        for P in paths:4 blocks1:1; do q=${P%%:*}; L=$H/logs/$q$S.log; : > $L.w; for w in $(grep -oE '^  exit [0-9]+ \([a-z0-9]+' $H/../w352-review/logs/$q-fix.log | sed 's/.*(//'); do
          K=1 TH=${P#*:} LINES=14 GREP="^$q: " p $q-one "fix:wt/w352b-julia" $q $w; done; done
        for q in paths blocks1; do echo "# $q: the fix's lines against w352's (the review's log), $(date -Is)" > $H/logs/$q$S.log
          diff <(grep "^$q: " $H/../w352-review/logs/$q-fix.log | cut -c1-120 | sort) <(grep '^fix' $H/logs/$q-one.log | sed "s/ $q: /\n$q: /g" | grep "^$q: " | cut -c1-120 | sed 's/ *$//' | sort) >> $H/logs/$q$S.log && echo "no difference" >> $H/logs/$q$S.log; rm -f $H/logs/$q$S.log.w
          echo "ways with an exit status other than 0: $(grep '^fix' $H/logs/$q-one.log | grep -vc 'exit 0')" >> $H/logs/$q$S.log; done ;;
  sticky) source $H/../../../../env.sh > /dev/null 2>&1; R=$TW_ROOT; L=$H/logs/sticky$S.log; echo "# sticky blocks $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg): instructions by perf stat" > $L
        for k in 1 2 3; do for h in plain lib fail; do for b in $B; do IFS=: read l t e <<< $b; D=$R/wt/w352b-depot/$l
          o=$(env JULIA_DEPOT_PATH=$D:$R/.julia-depot: JULIA_LOAD_PATH=$D/pkgs:@stdlib perf stat -x, -e instructions:u -o $D/ps.txt $R/$t/julia -t1 --startup-file=no $H/../w352-review/prog/sticky.jl $h blocks 2>&1 | grep -E '^sticky: (plain|lib|fail)' | cut -c1-80)
          echo "$h $l $k: $o, $(awk -F, '/instr/{printf "%.3f G instructions", $1/1e9}' $D/ps.txt)" >> $L; done; done; done; sort -o $L $L ;;
  cost) for x in 0 40; do for w in fail pass; do K=3 PAR=3 p endcost$S "$B" endcost $w 400 $x; done; done ;;
  esac; done
