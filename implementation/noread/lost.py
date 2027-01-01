# lost.py (logs/engrev/table-base.tsv, table-noread.tsv): the operations of `gen.jl` that the head before passed and the stage refuses, with the call that decides; and the other way
import os,sys,re
d=os.path.join(os.path.dirname(os.path.abspath(__file__)),'logs')
def rows(x):
    r={}
    for l in open(f'{d}/engrev/table-{x}.tsv'):
        a=l.rstrip('\n').split('\t')
        if len(a)>7: r[tuple(a[:3])]=a
    return r
o,n=rows('base'),rows('noread')
W=lambda a: re.sub(r'\bS\d+(_\w+)?','S',re.sub(r'(^.*?PackageCheckError\s*)','',a[7]))[:int(os.environ.get('WIDTH','210'))]
print('before:',len(o),'pass',sum(a[3]=='pass' for a in o.values()),'; now:',len(n),'pass',sum(a[3]=='pass' for a in n.values()))
for t,(x,y) in (('LOST',(o,n)),('NEW',(n,o))):
    k=[k for k in o if k in n and x[k][3]=='pass' and y[k][3]!='pass']
    print(t,len(k))
    for q in sorted(k): print(' ',*q,'|',x[q][4],'|',W(y[q]))
