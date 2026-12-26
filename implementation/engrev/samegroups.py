# the holes of override-on (stage turn) and override-sole in the groups that both runs have whole: python3 samegroups.py
import re,collections,os
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'logs')
def rows(d,i): return [l.rstrip('\n').split('\t') for l in open(f'{D}/{d}/{i}.tsv')]
key=lambda a:(a[0],a[1],a[2],re.sub(r' #\d+/\d+/\d+$','',a[4]) if len(a)>4 else '')
hole=lambda a: len(a)>6 and a[3] in('WRONG','NOBUILD') and a[6]=='C passes'
N=lambda a: len(a)>6
tot=collections.Counter()
for i in range(24):
    A=[a for a in rows('override-on',i)]; B=[a for a in rows('override-sole',i)]
    n=min(len(A),len(B)); same=sum(key(a)[:3]==key(b)[:3] for a,b in zip(A,B))
    tot['on rows']+=sum(map(N,A)); tot['on holes']+=sum(map(hole,A)); tot['sole rows']+=sum(map(N,B)); tot['sole holes']+=sum(map(hole,B))
    ca=collections.Counter(key(a)[:3] for a in A); cb=collections.Counter(key(b)[:3] for b in B)
    G=[g for g in ca if ca[g]==cb.get(g)]
    print(i,len(A),len(B),'groups',len(ca),len(cb),'equal',len(G))
    for g in G:
        tot['common on']+=sum(N(a) for a in A if key(a)[:3]==g); tot['common on holes']+=sum(hole(a) for a in A if key(a)[:3]==g)
        tot['common sole']+=sum(N(a) for a in B if key(a)[:3]==g); tot['common sole holes']+=sum(hole(a) for a in B if key(a)[:3]==g)
print(tot)
