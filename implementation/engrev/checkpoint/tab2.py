# engjudge: where the open type sits in the calls answered by reading: at an argument itself (the type's owner may add a method), or only inside
# another type's parameters (Vector{S}, Tuple{Int,S}: only by an ownership rule that counts parameters may another package add a method)
import glob,re,collections,os
E=os.path.dirname(os.path.abspath(__file__))
norm=lambda s: re.sub(r'TraitWorld\.StandIns\.Opaque_\w+|TraitWorld\.Opaque\{\d+\}','S',s)
def split_top(s):
    out=[];d=0;cur=''
    for ch in s:
        if ch in '{(':d+=1
        if ch in '})':d-=1
        if ch==',' and d==0: out.append(cur.strip());cur=''
        else: cur+=ch
    out.append(cur.strip()); return out
c=collections.Counter(); byfn=collections.defaultdict(collections.Counter); ex=collections.defaultdict(list); seen=set()
for f in glob.glob(f'{E}/logs/*-read-*.log'):
    for l in open(f,errors='replace'):
        a=l.rstrip('\n').split('\t')
        if a[0]!='R' or a[2]!='pass': continue
        s=norm(a[4])
        if (a[1],s) in seen: continue
        seen.add((a[1],s))
        m=re.match(r"Tuple\{(.*)\}( where .*)?$",s)
        if not m: c['unparsed']+=1; continue
        ps=split_top(m.group(1)); fn=ps[0]; ps=ps[1:]
        name=re.sub(r'^typeof\((.*)\)$',r'\1',fn)
        top=[i for i,p in enumerate(ps) if re.fullmatch(r'S|Type\{S\}',p)]
        nest=[i for i,p in enumerate(ps) if 'S' in re.sub(r'[A-Za-z_.]*[A-RT-Za-z_.]+S|S[A-Za-z_]+','',p) and i not in top and re.search(r'\bS\b',p)]
        cls='top' if top else ('nested' if nest else ('callee' if re.search(r'\bS\b',fn) else 'none'))
        c[cls]+=1; byfn[name][cls]+=1
        if len(ex[(name,cls)])<2: ex[(name,cls)].append(s[:170])
print(dict(c))
for n,v in sorted(byfn.items(), key=lambda kv:-sum(kv[1].values()))[:32]:
    print(' ',n,dict(v)); 
    for cls in v:
        for e in ex[(n,cls)][:1]: print('      ',cls,':',e)
