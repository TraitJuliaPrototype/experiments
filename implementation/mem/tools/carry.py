# carry.py <round file> [n]: how many (type, set place) arrivals each single flow, or single source of flows, carries alone:
# those that are gone without it
import sys,re
from collections import defaultdict,deque
back=defaultdict(set); used=defaultdict(set)
for l in open(sys.argv[1],errors='replace'):
    if l.startswith('  flow: '):
        a,b=l[8:].rstrip('\n').split(' -> ',1); b,_,s=b.partition('   (in '); back[b].add(a)
    elif l.startswith('  used: '):
        a,b=l[8:].rstrip('\n').split(' AT ',1); b,_,s=b.partition('   (in '); used[b].add(a)
sets=[P for P in set(back)|set(used) if not P.startswith(('a field','the ','Any','memory'))]
def total(cut=None,src=None):
    n=0
    for P in sets:
        seen={P}; q=deque([P]); M=set()
        while q:
            x=q.popleft(); M|=used.get(x,set())
            for y in back.get(x,()):
                if y==src or (y,x)==cut or y in seen: continue
                seen.add(y); q.append(y)
        n+=len(M)
    return n
T=total(); print('places',len(sets),'arrivals',T,'flows',sum(map(len,back.values())))
import heapq
outs=defaultdict(int)
for b,A in back.items():
    for a in A: outs[a]+=1
R=[]
for a in heapq.nlargest(12,outs,key=outs.get): R.append((T-total(src=a),'all from '+a,outs[a]))
for b in back:
    if 'Any' in back[b]: R.append((T-total(cut=('Any',b)),'Any -> '+b,1))
for x in sorted(R,reverse=True)[:int(sys.argv[2]) if len(sys.argv)>2 else 15]: print(x[0],x[2],x[1][:200])
