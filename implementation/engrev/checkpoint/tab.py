# engjudge: from logs/{port,comp}-{read,noread}-*.log: the entries that pass with the engine as it is and are lost without its reading of
# Julia's code at open values; and the calls at an open value that the engine answers by reading (rows of kind :residual), by function.
import glob,re,collections,os
E=os.path.dirname(os.path.abspath(__file__))
def load(v):
    d={}
    for f in glob.glob(f'{E}/logs/*-{v}-*.log'):
        kind=os.path.basename(f).split('-')[0]
        for l in open(f,errors='replace'):
            a=l.rstrip('\n').split('\t')
            if a[0]=='V': d.setdefault((kind,a[1]),{})[(a[2],a[4])]=(a[3],a[5] if len(a)>5 else '')
    return d
rd,no=load('read'),load('noread')
norm=lambda s: re.sub(r'TraitWorld\.StandIns\.Opaque_\w+|TraitWorld\.Opaque\{\d+\}','S',s)
tot=[0,0,0,0]
print('module | entries | pass, engine as it is | of them with a call answered by reading | pass without reading | lost')
for k in sorted(rd):
    p=[e for e,(v,_) in rd[k].items() if v=='pass']; r=[e for e in p if 'residual=' in rd[k][e][1]]
    n=no.get(k,{}); q=[e for e in p if n.get(e,('',))[0]=='pass']
    print(k[0],k[1],'|',len(rd[k]),'|',len(p),'|',len(r),'|',len(q) if n else 'no log','|',len(p)-len(q) if n else '')
    for i,x in enumerate((len(rd[k]),len(p),len(r),len(q))): tot[i]+=x
print('all |',tot[0],'|',tot[1],'|',tot[2],'|',tot[3],'|',tot[1]-tot[3])
fn=collections.Counter(); sg=collections.Counter(); perk=collections.defaultdict(set); fnmods=collections.defaultdict(set)
for f in glob.glob(f'{E}/logs/*-read-*.log'):
    kind=os.path.basename(f).split('-')[0]; seen=set()
    for l in open(f,errors='replace'):
        a=l.rstrip('\n').split('\t')
        if a[0]!='R' or a[2]!='pass': continue
        s=norm(a[4]); m=re.match(r'Tuple\{(typeof\(([^)]*)\)|Type\{([\w.]+))',s); name=(m.group(2) or 'Type{'+m.group(3)+'}') if m else s[:30]
        if (a[1],s) in seen: continue
        seen.add((a[1],s)); sg[s]+=1; fn[name]+=1; perk[kind].add(name); fnmods[name].add(a[1])
print('distinct calls answered by reading (function, types; stand-ins alike):',len(sg),'; functions:',len(fn))
print('functions by the number of distinct calls, with the modules that make them:')
for n,c in fn.most_common(45): print(' ',c,n,len(fnmods[n]))
print('ports only:',len(perk['port']),'comp only:',len(perk['comp']),'both:',len(perk['port']&perk['comp']))
