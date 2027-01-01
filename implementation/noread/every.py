# every.py [before after]: the calls of every.jl's table that the head before passed and the stage refuses, by function, with the shapes; and the other way
import os,sys,collections
d=os.path.join(os.path.dirname(os.path.abspath(__file__)),'logs')
def rows(x):
    f=x if os.path.exists(x) else f'{d}/every-{x}.tsv'
    return {tuple(a[:3]):a[4] for a in (l.rstrip('\n').split('\t') for l in open(f)) if len(a)>4}
b,n=[rows(x) for x in (sys.argv[1:3] if len(sys.argv)>2 else ('base','noread'))]
for x in (sys.argv[1:3] if len(sys.argv)>2 else ('base','noread')):
    f=x if os.path.exists(x) else f'{d}/every-{x}.tsv'
    w=[a for a in (l.rstrip('\n').split('\t') for l in open(f)) if len(a)>5 and a[4]=='pass' and a[5].startswith('raises')]
    print('PASS AT ANY TYPE AND RAISE AT A BARE ONE',os.path.basename(f),len(w),' ; '.join(f'{a[0]}({a[1]}) {a[5]}' for a in w))
print('calls',len(b),len(n),'; pass before',sum(v=='pass' for v in b.values()),', now',sum(v=='pass' for v in n.values()),'; functions',len({k[0] for k in b}))
for t,x,y in (('LOST',b,n),('GAINED',n,b)):
    g=collections.defaultdict(lambda: collections.defaultdict(list))
    for k in x:
        if x[k]=='pass' and y.get(k)not in('pass',None): g[k[0]][k[1]].append(k[2].replace('T<:','') if k[2]!='T' else 'any')
    print(t,sum(len(s) for s in g.values()),'of',len(g),'functions')
    for f in sorted(g): print('  ',f,'|',' ; '.join(f"({c})"+('' if len(w)>1 else ':'+w[0]) for c,w in sorted(g[f].items())))
