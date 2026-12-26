# the calls that decide a refusal at a union, by the function they name:   python3 causes.py <right|wrong> [glob of tsv files, default logs/gen/*.tsv]
import sys,glob,re,collections,os
D=os.path.dirname(os.path.abspath(__file__)); w=sys.argv[1]; F=glob.glob(sys.argv[2] if len(sys.argv)>2 else D+'/logs/gen/*.tsv')
c=collections.Counter(); ex={}; seen=set()
def cause(x):
    m=re.search(r'undeclared (?:typeof\((.+?)\)|(Type\{\w+))',x) or re.search(r'Tuple\{typeof\((.+?)\)',x) or re.search(r'(Type\{\w+\})',x)
    f=next((g for g in m.groups() if g),'?') if m else '?'
    r=re.search(r'read, (.*)',x)
    inner=''
    if r:
        q=re.search(r'`(\S+)` calls `(\w+)\(',r[1]); inner=' > '+(f'{q[1]} calls {q[2]}' if q else re.sub(r'Tuple\{.*|\(.*','',r[1])[:50])
    k=x.split(' ')[0]
    if not m: f=re.sub(r'[{(:].*','',x)[:60]
    return f'{f}{inner}' if k=='notyet' else f'[{k}] {f}'
for g in F:
    for l in open(g):
        a=l.rstrip('\n').split('\t')
        if len(a)<9 or a[3]=='pass' or a[5]!=w or a[6]!='parts right' or (a[0],a[1]) in seen: continue
        seen.add((a[0],a[1])); k=cause(a[8]) if a[7]=='itself' else 'a function of the group it calls' ; c[k]+=1; ex.setdefault(k,(a[0],a[1],a[8][:230]))
print(sum(c.values()),'functions')
for k,v in c.most_common(45): print(v,k,'   ',ex[k])
