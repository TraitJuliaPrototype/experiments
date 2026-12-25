#!/usr/bin/env python3
# rounds.py [log]: per mode, the rounds of a check with their frames, and the median seconds of the second and third checks: the rounds' own inference, and the whole check
import re,sys,collections,statistics as st,os
f=sys.argv[1] if len(sys.argv)>1 else os.path.join(os.path.dirname(os.path.abspath(__file__)),'logs/rounds.log')
own=collections.defaultdict(list);chk=collections.defaultdict(list);first=collections.defaultdict(list);fr={};m=None;cur=[];k=0
n=lambda s: float(s.split()[-1])
for l in open(f,errors='replace'):
    if l.startswith('== '): m=l.split()[1];cur=[];k=0;checks=[]; continue
    if l.startswith('MEM|') and '|round ' in l:
        p=l.split('|')
        if p[2]=='round 1': cur=[]; checks.append(cur)
        cur.append((int(n(p[3])),n(p[4])-n(p[5])-n(p[6])))
    if l.startswith('CHECK'):
        k+=1; s=float(l.split()[-2]); (first if k==1 else chk)[m].append(s)
        if k==3:
            for c in checks[1:]: own[m].append(sum(x[1] for x in c)); fr[m]=[x[0] for x in c]
print(open(f).readline().strip()); print("| mode | frames per round | rounds' inference, s | whole check, s | first check, s |\n|---|---|---|---|---|")
for m in own: print(f"| {m} | {' + '.join(map(str,fr[m]))} = {sum(fr[m])} | {st.median(own[m]):.2f} ({min(own[m]):.2f} to {max(own[m]):.2f}, n={len(own[m])}) | {st.median(chk[m]):.2f} | {st.median(first[m]):.1f} |")
