# members.py <round file> [regex]: the types that reach each set-like place; with a regex: the places it matches, each type with its shortest way
import re,sys
from collections import defaultdict,deque
back=defaultdict(dict); used=defaultdict(dict)
for l in open(sys.argv[1],errors='replace'):
    if l.startswith('  flow: '):
        a,b=l[8:].rstrip('\n').split(' -> ',1); b,_,s=b.partition('   (in '); back[b][a]=s[:-1]
    elif l.startswith('  used: '):
        a,b=l[8:].rstrip('\n').split(' AT ',1); b,_,s=b.partition('   (in '); used[b][a]=s[:-1]
def reach(P):
    prev={P:None}; q=deque([P]); M={}
    while q:
        x=q.popleft()
        for t in used.get(x,{}): M.setdefault(t,x)
        for y in back.get(x,{}):
            if y not in prev: prev[y]=x; q.append(y)
    return M,prev
if len(sys.argv)<3:
    R=[]
    for P in set(back)|set(used):
        if P.startswith(('a field','the ','Any')): continue
        M,prev=reach(P); R.append((len(M),len(prev),P))
    for x in sorted(R,reverse=True)[:45]: print(x[0],x[1],x[2][:170])
else:
    for P in set(back)|set(used):
        if not re.fullmatch(sys.argv[2],P): continue
        M,prev=reach(P); print('##',P[:200],len(M)); k=0
        for t in sorted(M,key=lambda t:len(t)):
            if len(sys.argv)>3 and not re.search(sys.argv[3],t): continue
            k+=1
            if k>int(sys.argv[4] if len(sys.argv)>4 else 6): break
            print('  ',t[:150]); x=M[t]; print('       at',x[:150],' in',used[x][t][:140])
            while prev[x] is not None: y=prev[x]; print('       ->',y[:170],'  in',back[y][x][:120]); x=y
