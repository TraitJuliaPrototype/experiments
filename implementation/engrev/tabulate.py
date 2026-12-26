# the table's three columns side by side (engine, present check, engine without reading Julia's code), and what `builds_ahead(C)` says in override-on-ahead
import glob,collections,re
def rows(x):
    d={}
    for f in glob.glob(f'logs/{x}/*.tsv'):
        for l in open(f):
            a=l.rstrip('\n').split('\t'); d[tuple(a[:3])]=a
    return d
on,no,off=rows('table-on'),rows('table-on-noread'),rows('table-off')
P=lambda a,b: dict(collections.Counter((a[k][3],b[k][3]) for k in a if k in b))
print('rows',len(on),len(off),len(no)); print('(engine, present)',P(on,off)); print('(engine, no reading)',P(on,no)); print('(present, no reading)',P(off,no))
fs=collections.Counter()
for k in on:
    if on[k][3]=='pass' and no[k][3]!='pass':
        w='\t'.join(no[k]); m=re.findall(r"undeclared typeof\((\S+?)\)",w) or re.findall(r"undeclared (Type\{\w+)",w) or re.findall(r"Tuple\{typeof\(([\w.!]+)\)",w)
        fs[(m or ['?'])[0]]+=1
print('lost without reading, by first function named:',len(fs),fs.most_common())
c=collections.Counter()
for f in glob.glob('logs/override-on-ahead/*.tsv'):
    for l in open(f):
        a=l.rstrip('\n').split('\t')
        if len(a)>7 and a[6]=='C passes': c[(a[3],a[7][:16])]+=1
print('typed caller C passes; what the run or build says, what builds_ahead(C) says:',dict(c))
