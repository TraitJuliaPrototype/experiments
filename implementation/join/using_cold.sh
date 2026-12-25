#!/bin/bash
# the session's `using` at a prompt where the images are not in the file cache (they are dropped from it before each run), `next` and this stage in strict alternation, store on.
# logs/using-cold.log      tools-local/onnode.sh -c 4 -m 20G -t 40:00 -- bash <this> [rounds]
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/using-cold.log; : > $L; export ENGINE=off DSET=script STORE=1
printf '#-- using\nusing TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics\n' > /p/projects/coen/julia-trait-bound/wt/join-tmp/using-cold-in.jl
for i in $(seq 0 ${1:-12}); do for a in next join; do ( export STAGE=$a; source $H/common.sh; [ $i = 0 ] && header >> $L
  for f in $(find ${JULIA_DEPOT_PATH%%:*}/compiled $JT/usr/lib/julia $JT/usr/share/julia/compiled -name '*.so' -o -name '*.ji'); do dd if=$f iflag=nocache count=0 2> /dev/null; done
  python3 -I $I/sch/prompt.py --tsv $TMPDIR/uc.tsv $TMPDIR/using-cold-in.jl -- $J --banner=no --history-file=no --project=$WORK > /dev/null 2>&1; [ $i = 0 ] || awk -F'\t' -v a=$a '/^using/{print "C", a, $2 * 1000}' $TMPDIR/uc.tsv >> $L ); done; done
python3 -I - $L <<'P' | tee -a $L
import sys, statistics as s, collections
d = collections.defaultdict(list)
for l in open(sys.argv[1]):
    f = l.split()
    if f and f[0] == 'C': d[f[1]].append(float(f[2]))
for k, v in d.items(): print('S', k, 'using %.0f ms, least %.0f, most %.0f; median of %d' % (s.median(v), min(v), max(v), len(v)))
P
