# E-923: the entries that do not pass, by cause, from logs/obligations-*.log (NP and F lines). A fault at a value the check
# already knows as `Any` only (a cascade) counts for no cause where the entry has another fault.
import re,sys,collections
L=open(sys.argv[1]).read().split('\n'); E=[]
for l in L:
    p=l.split('\t')
    if l.startswith('NP\t'): E.append(dict(core=p[1],v=p[2],sig=p[3],line=p[4],f=[]))
    elif l.startswith('F\t'): E[-1]['f'].append((p[1],p[2],p[3]))
RULES=[
 ('S1 surface: a container function of Base has no declaration in the variable\'s terms', r"undeclared typeof\((getindex|push!|iterate|append!|copy|map|setindex!|length|view|collect|similar|first|last|pop!|resize!|sizehint!|empty!|vcat|zero|one)\)"),
 ('S2 surface: convert into a typed field, or getproperty and hasproperty, undeclared', r"undeclared typeof\((convert|getproperty|setproperty!|hasproperty|propertynames)\)|undeclared Type\{(Vector|Set|Array)"),
 ('S3 surface: numbers and text of an open value (Float64(x), string(x), sqrt(x))', r"Tuple\{Type\{Float64\}, TraitWorld\.Opaque|undeclared Type\{(Float64|String|Int64)\}|undeclared typeof\((string|sqrt|abs|min|max|\+|\*|-|/|<|isless)\)"),
 ('E1 engine: no check signature for a contract\'s bare operation', r"not yet: a check signature \(\)"),
 ('E2 engine: too many methods or arms, or an arm it cannot narrow to', r"more than 60 methods|no stand-in stands under|not yet: narrowing|an assertion at a type that holds"),
 ('E3 engine: another package\'s code whose own check is not run or not kept', r"no check discharged"),
 ('D1 rule: a member\'s form handed on: compiled_for(x), a wrapper or a record of its form', r"Compiled|_A\b.*PartialFn|PartialFn\{_A"),
 ('D2 rule: the package\'s own function given to another owner\'s function', r"given the module's code|run by another owner's code|callee that holds a stand-in"),
 ('P1 port: helper methods chosen by the argument\'s type, none for some type under the bound', r"^nomethod"),
 ('P2 port: a test whose result is no Bool', r"needs a Bool: its condition is Base\.BoolLike"),
 ('P3 port: another package\'s undeclared function', r"another package's undeclared function"),
]
tot=collections.defaultdict(lambda: collections.Counter()); only=collections.defaultdict(lambda: collections.Counter()); ex=collections.defaultdict(list)
sets=collections.Counter()
for e in E:
    cs=set()
    for k,w,x in e['f']:
        t=k+' '+x
        for n,r in RULES:
            if re.search(r,t if r.startswith('^') else x): cs.add(n[:2]); ex[n[:2]].append((e['sig'].split('(')[0],w)); break
    e['c']=cs or {'?'}
    for c in e['c']: tot[e['core']][c]+=1
    if len(e['c'])==1: only[e['core']][next(iter(e['c']))]+=1
    sets[(e['core'],e['v'],' '.join(sorted(e['c'])))]+=1
names={n[:2]:n for n,_ in RULES}; names['?']='?  unclassified'
for c in ('TableCore','ODECore'):
    print(c,'entries that do not pass',sum(e['core']==c for e in E))
    for k in names: 
        if tot[c][k]: print(f"  {tot[c][k]:3d} entries, {only[c][k]:3d} with no other cause: {names[k]}   e.g. "+', '.join(f'{a} {b}' for a,b in list(dict.fromkeys(x for x in ex[k]))[:4]))
print('by set of causes:')
for k,n in sorted(sets.items(),key=lambda x:-x[1]): print('  ',n,*k)
for e in E:
    if '-v' in sys.argv: print(e['core'],e['line'],e['v'],e['sig'][:90],sorted(e['c']))
    if e['c']=={'?'}: print('  unclassified:',e['core'],e['sig'][:100],e['f'][:3])
