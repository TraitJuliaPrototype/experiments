#!/bin/bash
# probes/solver.jl: v1.13.2, and `all` on the base and on the stage's julia, three processes each by turns; the least: logs/solver.log
#   tools-local/onnode.sh -c 8 -m 40G -t 1:00:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/solver.log; T=$(mktemp -d /p/tmp/$USER/tw/own/solver.XXXX)
{ for a in plain base own; do ( A=$a; source $H/common.sh; header ); done
for i in 0 1 2 3; do for a in plain base own; do for m in product all; do [ $a$m = plainall ] && continue
  ( A=$a; source $H/common.sh; upstream; F=; [ $m = all ] && F=--compile-by-facts=all; $J $F --project=$UP $H/probes/solver.jl > $T/$a-$m-$i 2> $T/err-$a-$m-$i || { echo "$a $m $i failed"; tail -5 $T/err-$a-$m-$i; } )
done; done; done
python3 -I - $T <<'P'
import sys,glob,os
R={}; K=[]
for f in glob.glob(sys.argv[1]+'/[pbo]*'):
    a,m,i=os.path.basename(f).split('-')
    if i=='0': continue
    for l in open(f):
        p=[x.strip() for x in l.split('\t')]
        if p[0]=='ROW': p[1] in K or K.append(p[1]); R.setdefault((p[1],a+' '+m),[]).append(float(p[2]))
C=['plain product','base product','own product','base all','own all']
print(f"{'ms, the least of three processes':34}"+''.join(f"{c:>16}" for c in C))
for k in K: print(f"{k:34}"+''.join(f"{min(R.get((k,c),[float('nan')])):16.4f}" for c in C))
P
} > $L 2>&1; cat $L; rm -r $T
