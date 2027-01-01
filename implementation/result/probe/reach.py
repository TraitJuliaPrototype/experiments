# The functions of Julia's runtime that only the check of a member at its first use reaches: a walk over the function bodies of src/, from the entries given (SEED: with who else calls them).   in a julia tree: python3 <this> <entries, by comma>     logs/reach.log
import re,sys,glob
files=[f for f in glob.glob('src/*.c')+glob.glob('src/*.cpp')+glob.glob('src/*.h')]
funcs={}  # name -> (file, a, b)
text={}
top={}
for f in files:
    L=open(f,errors='replace').read().split('\n'); text[f]=L
    i=0
    while i<len(L):
        l=L[i]
        if l=='{' or (l.endswith('{') and re.match(r'^(static|JL_DLLEXPORT|STATIC_INLINE|void|int|jl_|size_t|extern|NOINLINE)',l) and '(' in l):
            # header: back to first line of it
            h=i
            if l=='{':
                h=i-1
                while h>0 and not re.match(r'^[A-Za-z]',L[h]): h-=1
            m=None
            for m0 in re.finditer(r'(\w+)\s*\(',' '.join(L[h:i+1])):
                if m0.group(1) not in('__attribute__','JL_DLLEXPORT'): m=m0;break
            j=i
            while j<len(L) and L[j]!='}': j+=1
            if m:
                c=h
                while c>0 and L[c-1].startswith('//'): c-=1
                funcs.setdefault(m.group(1),(f,c,j))
            i=j
        i+=1
word=re.compile(r'\b[A-Za-z_]\w*\b')
refs={}
owner={}
for n,(f,a,b) in funcs.items():
    for k in range(a,b+1): owner[(f,k)]=n
proto=re.compile(r'^(static|JL_DLLEXPORT|extern|void|int|jl_|STATIC_INLINE).*\).*;\s*(//.*)?$')
for f,L in text.items():
    for k,l in enumerate(L):
        if l.startswith('//') or proto.match(l) : continue
        s=l.split('//')[0]
        for w in word.findall(s):
            if w in funcs and owner.get((f,k))!=w: refs.setdefault(w,set()).add(owner.get((f,k),'<top %s:%d>'%(f,k+1)))
for f in glob.glob('Compiler/src/**/*.jl',recursive=True)+glob.glob('base/**/*.jl',recursive=True)+glob.glob('stdlib/*/src/*.jl'):
    for k,l in enumerate(open(f,errors='replace')):
        for w in re.findall(r'\bjl_\w+|\bijl_\w+',l):
            if w in funcs: refs.setdefault(w,set()).add('<%s:%d>'%(f,k+1))
seeds=set(sys.argv[1].split(','))
dead=set(seeds)
ch=True
while ch:
    ch=False
    for n in funcs:
        if n in dead: continue
        r=refs.get(n,set())
        if r and r<=dead: dead.add(n); ch=True
tot=0
for n in sorted(dead,key=lambda n: funcs.get(n,('',0,0))):
    if n not in funcs: print('??',n); continue
    f,a,b=funcs[n]; tot+=b-a+1; print(f,a+1,b+1,b-a+1,n, 'SEED '+str(sorted(refs.get(n,set())-dead))[:150] if n in seeds else '')
print('lines',tot,'functions',len(dead))
