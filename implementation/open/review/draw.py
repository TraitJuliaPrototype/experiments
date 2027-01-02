# question 5: the counts again from logs/unions.tsv.gz, and 20 of the methods said to take a union, drawn at random (seed 20270102)
import gzip,random,collections,re
L=[l.rstrip('\n').split('\t')[1:] for l in gzip.open('../logs/unions.tsv.gz','rt')]
mods=['TableCore','CSVCore','PlotCore','Backend','TraitArrayTools','ODECore','Uncertain','RingBuffers','SortedMaps','Numerics','TextTables','Lab']
G=collections.defaultdict(list)                       # (a written definition once, as unions.py counts)
for l in L:
    if l[0]=='M' and l[1] in mods and l[3]!='_equation_value': G[(l[1],l[2],l[3])].append(l)
state=lambda ms: (lambda st: 'one' if 'one' in st else 'takes' if 'takes' in st else st[0] if 'refused' not in st else 'refused')([m[8] for m in ms])
num=re.compile(r'<:(\w+\.)*(FloatLike|IntegerLike|Arithmetic|StateNumber|WideNumber|RealNumber|Real|Number)')
number=lambda k: bool(num.search(' '.join(m[5] for m in G[k])))
def row(what,ks):
    for b in (None,True,False):
        c=collections.Counter(state(G[k]) for k in ks if b is None or number(k)==b); a=c['one']+c['takes']
        print('%-32s %-10s one %3d, takes %3d: %3.0f %%   (alone %d, refused %d)'%(what,{None:'all',True:'number',False:'no number'}[b],c['one'],c['takes'],100*c['one']/max(a,1),c['alone'],c['refused']))
row('twelve modules',G); row('without Uncertain',[k for k in G if k[0]!='Uncertain']); row('without Uncertain, Numerics',[k for k in G if k[0] not in('Uncertain','Numerics')]); row('without ODECore',[k for k in G if k[0]!='ODECore']); row('ODECore',[k for k in G if k[0]=='ODECore'])
print('one type, no number bound:'); [print('   ',*k,G[k][0][5]) for k in G if state(G[k])=='one' and not number(k)]
M=[l for ms in G.values() for l in ms]
T=sorted(l for l in M if l[8]=='takes')
random.seed(20270102); s=random.sample(T,20)
for l in sorted(s): print('\t'.join(l[1:]))
