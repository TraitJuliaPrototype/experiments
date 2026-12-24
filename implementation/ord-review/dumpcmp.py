# dumpcmp.py <dump a> <dump b>: result types, effects and G2 of dump.jl's rows that both have; a type that differs other than Any->typed is listed (two methods under one signature show as a difference)
import sys
from collections import Counter
exec(open(sys.argv[0].replace('dumpcmp','dumpread')).read().split("a,b=")[0])
a,b=map(rd,sys.argv[1:3]); n=0; C=Counter(); ex=[]
for k in a:
    if k in b:
        A={x[0]:x for x in a[k]}; B={x[0]:x for x in b[k]}
        for p in A:
            if p in B:
                x,y=A[p],B[p]; n+=1
                if x[1]!=y[1]:
                    c="Any->typed" if x[1]=="Any" else "typed->Any" if y[1]=="Any" else "other"; C[p+" type "+c]+=1; ex.append((c,k,p,x,y))
                if x[2]!=y[2]: C[p+" effects "+("fewer bits" if int(x[2],16)&~int(y[2],16) else "")]+=1
                if x[3]!=y[3]: C[p+" G2 "+x[3]+"->"+y[3]]+=1
print(sys.argv[1:3],n,dict(C)); 
for e in ex:
    if e[0]!="Any->typed": print(e[0],e[1][:230],e[2],e[3][1][:120],"->",e[4][1][:120])
oa=Counter((k.split()[0],p[0]) for k in a if k not in b for p in a[k]); ob=Counter((k.split()[0],p[0]) for k in b if k not in a for p in b[k]); print("only a",oa.most_common(9)); print("only b",ob.most_common(9))
