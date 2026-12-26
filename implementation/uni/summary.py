# the counts per module from logs/count-f.log and logs/count-<module>/*, and each entry that does not pass with its cause, by pattern.   python3 summary.py > logs/summary.log
import glob,re,os,collections
D=os.path.dirname(os.path.abspath(__file__)); M='TableCore CSVCore PlotCore Backend TraitArrayTools RingBuffers SortedMaps TextTables Lab ODECore Numerics Uncertain'.split()
def lines(m):
    fs=[D+'/logs/count-f.log'] if os.path.exists(D+'/logs/count-f.log') and not os.path.isdir(f'{D}/logs/count-{m}') else sorted(glob.glob(f'{D}/logs/count-{m}/[0-9]*'))
    return [(f,l.rstrip('\n').split('\t')) for f in fs for l in open(f,errors='replace')]
def pattern(k,w):
    w=w or ''
    if 'Cairo' in w and 'getfield' in w: return 'instrument'
    if re.search(r'typeof\((convert|setindex!|setproperty!)\)|calls `convert|`collect`|convert\(V, v\)|typeof\(tryparse\)|typeof\(cconvert',w): return 'a store or a conversion'
    if re.search(r'typeof\((\+|-|\*|/|sqrt|sum|zero|one|oftype|abs|abs2|inv|\^|sin|cos|exp|log|tanh|hypot|eps|typemax|Numerics\.samesign)\)',w): return 'arithmetic'
    if re.search(r'typeof\((<|<=|==|isless|isequal)\)',w): return 'a comparison'
    if re.search(r'Type\{(Uncertain\.)?Measurement|Type\{ODE|a new of|callee that holds|adapt_callbacks|event_affect!|var"##',w): return 'a type made from a value'
    return 'other'
tot=collections.Counter(); pats=collections.defaultdict(list)
print('module\tentries\twith a variable inside a type\tpass both readings\tpass alone, not with what they call\tdo not pass\tno answer')
for m in M:
    L=lines(m); n=v=0; clo={}; key={}; sig={}; last=None; one={}; first={}; killed=set(); beg=None
    for f,a in L:
        if a[0]=='DONE' and a[1]==m or a[0]=='DONE' and len(a)>2 and a[1]==m:
            q=re.search(r'entries (\d+), with a variable inside a type (\d+)',a[2]); n+=int(q[1]); v+=int(q[2])
        if len(a)<2: continue
        if a[0]=='BEGIN': beg=(a[2],a[3]); first[a[1]]=beg
        if a[0]=='KILLED': killed.add(first[a[1]])
        if a[0] in('ENTRY','V1','V2','V3','QUICK') and a[1]==m: last=(a[2],a[5]); one.setdefault(last,[]).append((a[0],a[4]))
        if a[0]=='  FAULT' and last and one[last][-1][1]!='pass': sig.setdefault(last,(a[1],a[2],a[3]))
        if a[0]=='CLOSED' and a[1]==m: clo[(last if last and last[0]==a[2] else (a[2],''))]=(a[3],a[4],a[5] if len(a)>5 else '')
    if m in('ODECore','Numerics','Uncertain'):            # (the entries from BEGIN: a killed part starts again, its count with it)
        ent={x for x in first}; n=len(ent); ks={first[x] for x in ent}; v=len({x for x in clo}|{k for k in one}|killed)
    p=[k for k,c in clo.items() if c[0]=='pass']; al=[k for k,c in clo.items() if c[0]!='pass' and c[1]!='itself']; no=[k for k,c in clo.items() if c[0]!='pass' and c[1]=='itself']
    na=[k for k in set(one)|killed if k not in clo and not any(k[0]==c[0] and (c[1]==k[1] or not k[1] or not c[1]) for c in clo)]
    print(m,n,v,len(p),len(al),len(no),len(na),sep='\t'); tot.update(n=n,v=v,p=len(p),al=len(al),no=len(no),na=len(na))
    for k in al+no: c=clo[k]; pats[pattern('',c[2])].append(f'{m}.{k[0]}\t{c[0]}\t{c[1]}\t{c[2][:230]}')
    for k in na: s=sig.get(k); pats[pattern('',' '.join(s)) if s else 'other'].append(f'{m}.{k[0]}\tno answer: killed\titself\t{" ".join(s)[:230] if s else "?"}')
print('all',*[tot[x] for x in('n','v','p','al','no','na')],sep='\t')
for p,x in sorted(pats.items(),key=lambda t:-len(t[1])):
    print(f'\n== {p}: {len(x)}'); print('\n'.join(x))
