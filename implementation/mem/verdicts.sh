#!/bin/bash
# verdicts.sh <probes log>: a line per program: what each mode's binary did against the session (same, DIES or DIFFERENT, refused)
awk '/^#####/{m=$2; sub("MEM=","",m); if(!(m in M)){M[m]=1; o[++k]=m}} /^== /{n=$2; sub(":","",n); if(!(n in S)){S[n]=1; p[++j]=n} R[n,m]=($0~/refused/)?"refused":"same"} /DIFFERENT/{if(R[n,m]!="MethodError")R[n,m]="DIFFERENT"} /MethodError/&&/binary/{if(R[n,m]=="DIFFERENT")R[n,m]="MethodError"} /^ +TRIP/{t[n,m]++}
END{printf "%-9s","";for(i=1;i<=k;i++)printf "%-22s",o[i];print "";for(q=1;q<=j;q++){printf "%-9s",p[q];for(i=1;i<=k;i++)printf "%-22s",R[p[q],o[i]] (t[p[q],o[i]]?" trip " t[p[q],o[i]]:"");print ""}}' <(grep -av "^MEM\|MEMBER" "$1")
