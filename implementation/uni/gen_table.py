# the random programs, tabulated: logs/gen (the proposed rule), logs/gen-killed (its groups that did not end, to the first fault), logs/gen-alt (the other rule), joined by seed, function and union.   python3 gen_table.py > logs/gen-table.log
import glob,os,collections
D=os.path.dirname(os.path.abspath(__file__))
def rows(d): return {(a[0],a[1],a[4]):a for f in glob.glob(f'{D}/logs/{d}/*.tsv') for l in open(f,errors='replace') for a in [l.rstrip('\n').split('\t')] if len(a)>7 and a[5] in('right','wrong')}
A,K,B=rows('gen'),rows('gen-killed'),rows('gen-alt'); K={k:a for k,a in K.items() if k not in A}; un={k:b for k,b in B.items() if k not in A and k not in K}
print(len(B),'calls (a function at a union, in both orders of its values); read whole',len(A),', to the first fault',len(K),', the reading does not end',len(un),'in',len({k[:2] for k in un}),'functions; those by what the calls do:',dict(collections.Counter(b[5] for b in un.values())))
print('to the first fault, by verdict:',dict(collections.Counter((a[3],a[5]) for a in K.values()))); A={**A,**K}
key=lambda a:(a[4],'wrong at one part alone too' if a[6]=='parts wrong' else a[5]); T=collections.defaultdict(collections.Counter)
for k,a in A.items():
    t=T[key(a)]; t['calls']+=1; t['rule takes']+=a[3]=='pass'; t['rule refuses']+=a[3]!='pass'
    b=B.get(k); t['other: asked']+=b is not None
    if b: t['other takes']+=b[7]=='builds'; t['other refuses']+=b[7]!='builds'; t['of them does not build']+=b[7]=='fails'
C=['calls','rule takes','rule refuses','other: asked','other takes','other refuses','of them does not build']
print('union','what the calls do',*C,sep='\t')
for k in sorted(T): print(*k,*[T[k][c] for c in C],sep='\t')
S=collections.Counter()
for t in T.values(): S.update(t)
for w in('right','wrong','wrong at one part alone too'):
    s=collections.Counter()
    for k,t in T.items():
        if k[1]==w: s.update(t)
    print('all',w,*[s[c] for c in C],sep='\t')
print('\nthe other rule over all its calls (no reading of the proposed rule needed):')
s=collections.Counter((b[5] if b[6]=='parts right' else b[5]+', wrong at one part alone too',b[7]) for b in B.values())
for k,n in sorted(s.items()): print(n,*k,sep='\t')
print('\nwrong and taken by the rule:'); [print(*a[:10],sep='\t') for a in A.values() if a[5]=='wrong' and a[3]=='pass']
