# programs.py [before after]: programs.sh's two tables: what passes on each, what the stage alone refuses, and where a trait's bound loses what no bound passes
import os,sys,collections
d=os.path.join(os.path.dirname(os.path.abspath(__file__)),'logs')
def rows(x): return {(int(a[0]),a[1]):a for a in (l.rstrip('\n').split('\t') for l in open(x if os.path.exists(x) else f'{d}/programs-{x}.tsv')) if len(a)>3}
b,n=[rows(x) for x in (sys.argv[1:3] if len(sys.argv)>2 else ('base','noread'))]
P=lambda r,k: r.get(k,['']*3)[2].startswith('pass') or 'fully typed, given' in r.get(k,['']*3)[2]
for w in ('any','Shape'):
    k=[q for q in n if q[1]==w and q in b]; c=collections.Counter((P(b,q),P(n,q)) for q in k)
    print(w,len(k),': both pass',c[True,True],', both refuse',c[False,False],', gained',c[False,True],', lost',c[True,False])
def show(t,ks,r):
    print(t,len(ks))
    for q in ks: print('  ',*q,r[q][3][:230],'|',r[q][2][60:330])
show('LOST',[q for q in n if P(b,q) and not P(n,q)],n)
for x,r in (('before',b),('now',n)): show(f'PASS AT ANY TYPE AND NOT AT A TRAIT, {x}:',[q for q in r if q[1]=='Shape' and P(r,(q[0],'any')) and not P(r,q)],r)
show('REFUSED BY BOTH',[q for q in n if q in b and not P(b,q) and not P(n,q)],n)
