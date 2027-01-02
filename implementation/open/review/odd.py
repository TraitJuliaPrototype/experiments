# odd.py <log ...>: the programs whose verdict is not what their author thinks, and a line of counts
import re,sys
for p in sys.argv[1:]:
    t=open(p).read().split('\n## ')[1:]; c={}
    for b in t:
        name=b.split('\n')[0]; want='right' if name.rstrip().endswith('| right') else 'wrong'
        v=re.search(r'^   = (.*)$',b,re.M); v=v.group(1) if v else 'NOT LOADED'; c[v]=c.get(v,0)+1
        if v in('WRONG PASS','NOT LOADED','REFUSED, RUNS') or (v=='ok')!=(want=='right'): print('\n##',p,'\n'.join(l[:900] for l in b.split('exits:')[0].rstrip().split('\n')))
    print('\n====',p,c)
