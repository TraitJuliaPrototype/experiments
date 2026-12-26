# gens.py: the random groups that both heads checked (logs/engrev-own/gen, logs/engrev/gen): what each says, and the call that decides where the stage alone refuses
import glob,os,re,collections,sys
d=os.path.join(os.path.dirname(os.path.abspath(__file__)),'logs')
def rows(x):
    r={}
    for f in glob.glob(f'{d}/{x}/gen/*.tsv'):
        for l in open(f):
            a=l.rstrip('\n').split('\t')
            if len(a)>4 and a[0].isdigit(): r[a[0]]=a
    return r
o,n=rows('engrev-own'),rows('engrev'); k=sorted(set(o)&set(n))
W=lambda a:(a[2].split() or ['-'])[0]
print('groups',len(o),len(n),'common',len(k))
c=collections.Counter((o[q][1],W(o[q]),n[q][1],W(n[q])) for q in k)
for a,b in c.most_common(): print(b,'before:',a[0],a[1],' now:',a[2],a[3])
print('WRONG that pass now and did not:',[q for q in k if n[q][1]=='pass' and W(n[q])!='ok' and not (o[q][1]=='pass' and W(o[q])!='ok')])
L=[q for q in k if o[q][1]!='A refused' and n[q][1]=='A refused']
R=[q for q in L if W(o[q])=='ok']; print('A refused now, not before:',len(L),'of which right',len(R))
def call(w):
    m=re.search(r"nothing states (?:what|at which types) `([^(`]+(?:\([^)]*\))?)",w)
    f=re.search(r"(?:nothing states (?:what|at which types) `|no method[^:]*: (?:Tuple\{)?(?:typeof\()?|left to dispatch[^:]*: Tuple\{(?:typeof\()?)([\w.!=<>+*/%^&|~-]+)",w)
    return f.group(1) if f else w[:60]
f=collections.Counter(call(n[q][4]) for q in R)
for a,b in f.most_common(40): print(b,a)
if len(sys.argv)>1:
    for q in R:
        if sys.argv[1] in call(n[q][4]): print(q,n[q][4][:400])
