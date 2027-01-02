#!/bin/bash
# the check's time a package, the head before and the stage by turns on one node, three rounds (passes.sh): logs/times.log      tools-local/onnode.sh -c 14 -m 60G -t 1:30:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); export T=$(mktemp -d /p/tmp/$USER/tw/openfix/times.XXXX)
for a in merged open; do A=$a PRE= bash $H/prep.sh > /dev/null 2>&1; done
for i in 1 2 3; do for a in merged open; do A=$a PRE= OUT=$T/$a-$i bash $H/passes.sh > /dev/null 2>&1; done; done
{ cat $T/merged-1/head $T/open-1/head; python3 -I - $T <<'P'
import sys,glob,re,collections
R=collections.defaultdict(list); E={}
for f in sorted(glob.glob(sys.argv[1]+'/*/*.log')):
    a=f.split('/')[-2].split('-')[0]
    for l in open(f):
        if l.startswith('MODULE'):
            p=l.rstrip('\n').split('\t'); R[p[1],a].append(float(p[4].split()[0])); E[p[1],a]=re.search(r'entries (\d+) pass (\d+)',p[3]).groups()
print(f"{'package':18}{'entries':>8}{'pass merged':>10}{'open':>8}{'s merged':>18}{'s open':>20}{'least':>10}")
S=[0,0]; P=[0,0,0]
for m in sorted({k[0] for k in R}):
    o,n=R[m,'merged'],R[m,'open']; S[0]+=min(o); S[1]+=min(n); P[0]+=int(E[m,'merged'][0]); P[1]+=int(E[m,'merged'][1]); P[2]+=int(E[m,'open'][1])
    print(f"{m:18}{E[m,'merged'][0]:>8}{E[m,'merged'][1]:>10}{E[m,'open'][1]:>8}{str(o):>20}{str(n):>20}{min(n)/min(o):>8.2f}")
print("in all", *P, f"least times {S[0]:.1f} s and {S[1]:.1f} s")
P
} > $H/logs/times.log 2>&1; cat $H/logs/times.log; rm -rf $T
