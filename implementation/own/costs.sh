#!/bin/bash
# what a user's second function or model compiles: probes/steps.jl for the ODE library and NetworkDynamics, three processes an arm by turns, the least of each: logs/costs<-LABEL>.log
#   tools-local/onnode.sh -c 8 -m 60G -t 1:00:00 -- bash <this>      (ENGINE=on; W="ode nd"; ARMS="base own")
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/costs${LABEL:+-$LABEL}.log; T=$(mktemp -d /p/tmp/$USER/tw/own/costs.XXXX)
{ for a in ${ARMS:-base own}; do ( A=$a; source $H/common.sh; header ); done
for i in 0 1 2 3; do for w in ${W:-ode nd}; do for a in ${ARMS:-base own}; do for m in product all; do
  ( export A=$a; source $H/common.sh; F=; [ $m = all ] && F=--compile-by-facts=all
    if [ $w = nd ]; then O=$TMPDIR/env-$a; export OUT=$O H0=$H; ( H=$I/../tools/oracles; R=$ROOT; source $H/envs.sh; env_for nd ) > $T/envnd-$a; P=$(tail -1 $T/envnd-$a); else P=$WORK; fi
    $J $F --project=$P --trace-compile=stderr --trace-compile-timing $H/probes/steps.jl $w > $T/$w-$a-$m-$i.out 2> $T/$w-$a-$m-$i.err; e=$?; [ $e = 0 ] || { echo "$w $a $m $i exit $e"; grep -v precompile $T/$w-$a-$m-$i.err | grep -v STEP | head -5; } )
done; done; done; done
python3 -I - $T <<'P'
import sys, glob, os, re
T=sys.argv[1]; R={}; N={}; order=[]
for f in sorted(glob.glob(T+'/*.out')):
    w,a,m,i=os.path.basename(f)[:-4].split('-')
    if i=='0': continue
    for l in open(f):
        p=l.rstrip('\n').split('\t')
        if p[0] in('STEP','RUN'):
            k=(w,m,p[1]); k in order or order.append(k); R.setdefault((k,a),[]).append([float(x) for x in p[2:]])
    s=None
    for l in open(f[:-4]+'.err'):
        if l.startswith('# STEP '): s=(w,m,l[7:].strip()); N[(s,a)]=0
        elif s and 'precompile(' in l: N[(s,a)]+=1
print(f"{'':60}" + ''.join(f"{a:>30}" for a in ('base','own'))); print(f"{'':60}" + 2*f"{'ms':>12}{'compiling':>10}{'new':>8}")
for k in order:
    print(f"{' '.join(k):60}" + ''.join((lambda v,n: f"{min(x[0] for x in v):12.1f}{(min(x[1] for x in v) if len(v[0])>1 else float('nan')):10.1f}{n:8}")(R.get((k,a),[[float('nan')]*2]), N.get((k,a),'')) for a in ('base','own')))
P
} > $L 2>&1; cat $L; rm -r $T
