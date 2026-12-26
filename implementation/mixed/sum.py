# sum.py LOG: per row, the least of the later calls (ms) and the first call's median (ms) of each arm; against plain.
import sys, statistics as st
A=['plain','product','all','mixed']; d={}; o=[]
for l in open(sys.argv[1]):
    p=l.rstrip('\n').split('\t')
    if len(p)<6: continue
    a=p[0].split()[0]; n=p[1].strip()
    if n not in o: o.append(n)
    d.setdefault(n,{}).setdefault(a,[]).append((float(p[2]),float(p[4]),p[5]))
print('SUM row\t'+'\t'.join(A)+'\tproduct/plain\tall/plain\tmixed/plain\tfirst: '+' '.join(A))
for n in o:
    m=[min(x[1] for x in d[n].get(a,[(0,float('nan'),'')])) for a in A]; f=[st.median(x[0] for x in d[n].get(a,[(float('nan'),0,'')])) for a in A]
    v={x[2] for a in d[n] for x in d[n][a]}
    print(f'SUM {n}\t'+'\t'.join(f'{x:.4f}' for x in m)+'\t'+'\t'.join(f'{x/m[0]:.2f}' for x in m[1:])+'\t'+' '.join(f'{x:.0f}' for x in f)+('' if len(v)==1 else '\tVALUES DIFFER '+str(v)))
