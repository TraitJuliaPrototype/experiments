#!/usr/bin/env python3
# summary.py: the tables of part 1 from logs/: per program and mode: accepted, sets, members, size, rounds, frames; then the members that differ from base's
import re,glob,os,sys,collections
H=os.path.dirname(os.path.abspath(__file__)); M=['base','base+nm','pre','pre+places','all','live','live+nm','live+places']
def last(lines):       # the last check or build of a log: its rounds, its members
    rounds=[];mem=set();done=None;cur=[];trip=0
    for l in lines:
        l=l.strip()
        if '|round ' in l and l.startswith('MEM|'): cur.append(l.split('|'))
        elif l.startswith('MEM|') and '|END|' in l: done=cur;cur=[];mem=set();trip=0
        elif l.startswith('MEMBER|'): p=l.split('|'); mem.add((p[1],p[2]))
        elif l.startswith('TRIP|'): trip+=1
    return done,mem,trip
def num(f): return float(f.split()[-1])
def row(prog,mode,lines,verdict):
    r,mem,trip=last(lines)
    if not r: print(prog,mode,verdict,'no rounds'); return None
    fr=[int(num(x[3])) for x in r]; s=sum(num(x[4])-num(x[5])-num(x[6]) for x in r)
    ms=collections.Counter(a for a,_ in mem)
    print(f"| {prog} | {mode} | {verdict} | {len(r)} | {' + '.join(map(str,fr))} = {sum(fr)} | {s:.1f} | {len(ms)} | {len(mem)} | {trip} |")
    return mem
print("| program | mode | verdict | rounds | frames inferred | s, without the trial's own | sets | members | tripped |\n|---|---|---|---|---|---|---|---|---|")
got={}
for a in ('table','report','plot','ode'):
    for m in M:
        f=f'{H}/logs/demo-{m}/mbuilds/w166c-o-{a}.build.log'
        if not os.path.exists(f): continue
        t=[l for l in open(f'{H}/logs/demo-{m}/mbuilds.txt') if l.startswith(a+' |')]
        c=[x.strip() for x in t[0].split('|')]; sec=re.search(r'after (\d+) s',t[0])
        got[a,m]=row(a,m,open(f,errors='replace').readlines(),f"{c[1]}, {c[3]}, {c[5]}, {c[6]}, {sec and sec[1]} s")
for m in M:
    f=f'{H}/logs/target-{m}.log'
    if not os.path.exists(f): continue
    L=open(f,errors='replace').read(); k=L.find("=== the build's log")
    b=re.search(r'^BUILD.*$',L,re.M); ch=re.findall(r'^CHECK (.*)$',L,re.M)
    got['target',m]=row('target, build',m,L[k:].splitlines(),b and b[0])
    # the third check of the session
    ends=[i for i in re.finditer(r'^MEM\|:\w+\|END.*$',L[:k],re.M)]; ends=ends[:3]
    if len(ends)==3: row('target, check',m,L[ends[1].end():ends[2].end()].splitlines(),'; '.join(ch))
for n in ('closed','prog'):
    f=f'{H}/logs/comp{"" if n=="closed" else "-prog"}.log'
    if not os.path.exists(f): continue
    for x in re.split(r'^== ',open(f,errors='replace').read(),flags=re.M)[1:]:
        h=x.splitlines()[0]; mm=re.match(r'(?:\w+ )?MEM=(\S+) build (.*)',h); out=re.search(r'^binary (.*)$',x,re.M)
        got['comp '+n,mm[1]]=row('comp '+n,mm[1],x.splitlines(),mm[2]+(', '+out[1] if out else ''))
print("\nMembers that differ from base's")
for (p,m),s in got.items():
    b=got.get((p,'base'))
    if m in('base',) or s is None or b is None: continue
    for t,d in (('+',s-b),('-',b-s)):
        by=collections.defaultdict(list)
        for a,c in d: by[a].append(c)
        for a,cs in sorted(by.items()): print(f"{p} | {m} | {t}{len(cs)} | {a[:110]} | {'; '.join(sorted(x[:90] for x in cs)[:6])}")
