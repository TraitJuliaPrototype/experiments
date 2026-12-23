# E-923 again, by distinct fault site (file:line) instead of by entry; the classes are classify.py's (b5).
#     python3 sites.py > logs/sites-r1.log     (reads ../b5/logs/obligations-r1.log)
import re,collections,os
L=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'../b5/logs/obligations-r1.log')).read().split('\n')
RULES=[('S1',r"undeclared typeof\((getindex|push!|iterate|append!|copy|map|setindex!|length|view|collect|similar|first|last|pop!|resize!|sizehint!|empty!|vcat|zero|one)\)"),
 ('S2',r"undeclared typeof\((convert|getproperty|setproperty!|hasproperty|propertynames)\)|undeclared Type\{(Vector|Set|Array)"),
 ('S3',r"Tuple\{Type\{Float64\}, TraitWorld\.Opaque|undeclared Type\{(Float64|String|Int64)\}|undeclared typeof\((string|sqrt|abs|min|max|\+|\*|-|/|<|isless)\)"),
 ('E1',r"not yet: a check signature \(\)"),('E2',r"more than 60 methods|no stand-in stands under|not yet: narrowing|an assertion at a type that holds"),
 ('E3',r"no check discharged"),('D1',r"Compiled|_A\b.*PartialFn|PartialFn\{_A"),
 ('D2',r"given the module's code|run by another owner's code|callee that holds a stand-in"),('P1',r"^nomethod"),
 ('P2',r"needs a Bool: its condition is Base\.BoolLike"),('P3',r"another package's undeclared function")]
core=None; sites=collections.defaultdict(set); ent=collections.defaultdict(set); cur=None; p1any=set(); p1all=set()
for l in L:
    p=l.split('\t')
    if l.startswith('NP\t'): core=p[1]; cur=(p[3],p[4])
    elif l.startswith('F\t') and core:
        k,w,x=p[1],p[2],p[3]; t=k+' '+x
        for n,r in RULES:
            if re.search(r,t if r.startswith('^') else x):
                sites[(core,n)].add(w); ent[(core,n)].add(cur)
                if n=='P1':
                    p1all.add((core,w,x[:150]))
                    if re.search(r"Tuple\{[^,]*, Any[,}]|, Any, |, Any\}",x): p1any.add((core,w,x[:150]))
                break
for c in ('TableCore','ODECore'):
    print(c, ' '.join(f"{n}: {len(ent[(c,n)])} entries at {len(sites[(c,n)])} lines;" for n,_ in RULES if sites[(c,n)]))
print("P1 distinct (line, call): ", len(p1all), "; with an argument already at Any (a cascade): ", len(p1any))
for c,n in (('ODECore','P1'),('ODECore','D2'),('ODECore','D1')): print(c,n,'lines:',' '.join(sorted(sites[(c,n)])))
