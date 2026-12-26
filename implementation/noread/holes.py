# holes.py <directory of override's tables> [full]: what became of each call that a second passed package gives a method with another result (../engrev/override.jl); the holes by the function called
import glob,sys,re,collections
rows=[l.rstrip('\n').split('\t') for f in glob.glob(sys.argv[1]+'/*.tsv') for l in open(f)]
R=[a for a in rows if len(a)>4]
print('rows',len(R)); c=collections.Counter((a[3],a[6] if len(a)>6 else '-') for a in R)
for k,n in c.most_common(): print(n,*k)
H=[a for a in R if a[3] in('WRONG','NOBUILD') and len(a)>6 and a[6]=='C passes']
print('holes',len(H),'(that build:',sum(a[3]=='WRONG' for a in H),')')
f=collections.Counter((a[2],re.sub(r'(Main\.)?[AB]\d+\.','',a[4].split(' #')[0])[:150]) for a in H)
for (b,w),n in sorted(f.items(),key=lambda x:x[0][1]): print(n,b,'|',w)
