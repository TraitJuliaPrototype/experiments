# [compare.py <label>, default on] the holes of override-<label> beside the same groups under the present check (override-off-with): a hole is WRONG or NOBUILD where the typed caller C passes
import glob,collections,re,os,sys
d=os.path.join(os.path.dirname(os.path.abspath(__file__)),'logs')
def rows(x):
    for f in glob.glob(f'{d}/{x}/*.tsv'):
        for l in open(f):
            a=l.rstrip('\n').split('\t')
            if len(a)>4: yield a
def fn(w): 
    m=re.search(r'typeof\(([^)]*\)?[^)]*?)\)',w); return m.group(1).split('.')[-1] if m else w[:30]
def res(w): return w.split(' ')[0]
P9=lambda s: s
off=collections.defaultdict(collections.Counter); aref=set()
for a in rows('override-off-with'):
    if a[3]=='A refused': aref.add((a[0],a[1],a[2])); continue
    off[(a[0],a[1],a[2],fn(a[4]),res(a[4]))]['B refused' if a[3]=='B refused' else a[3]+(' caught' if 'refused' in a[6] else ' passes')]+=1
c=collections.Counter(); f=collections.Counter(); n=0; un=collections.Counter()
for a in rows('override-'+(sys.argv[1] if len(sys.argv)>1 else 'on')):
    if len(a)<7: continue
    k=(a[0],a[1],a[2],fn(a[4]),res(a[4])); o=off.get(k)
    hole=a[3] in('WRONG','NOBUILD') and a[6]=='C passes'
    c[(a[3],a[5],a[6])]+=1
    if hole:
        n+=1; t='present refuses A' if (a[0],a[1],a[2]) in aref else 'no row' if not o else 'present passes too' if o.get('WRONG passes',0) or o.get('NOBUILD passes',0) else 'present catches it at C' if o.get('WRONG caught',0) or o.get('NOBUILD caught',0) else 'present refuses B' if o.get('B refused') else 'ok there'
        un[(a[3],a[5],t)]+=1; f[fn(a[4])]+=1
for k,v in c.most_common(): print(v,k)
print('holes',n)
for k,v in un.most_common(): print(v,k)
print(f.most_common(25))
