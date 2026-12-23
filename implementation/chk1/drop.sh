#!/bin/bash
# chk1 (E-961): which rows of the completed surface (../arch2/tier.jl) the three first-round ports need after the repairs: each row left out
# alone, the readings that then do not pass. A row that is needed is one assumption (or one declaration) somewhere.
#     tools-local/onnode.sh -c 16 -m 90G -t 1:00:00 -- bash wt/chk1-exp/implementation/chk1/drop.sh <label>
cd "$(dirname "$0")"; export l=$1 O=$(mktemp -d); source ./common.sh; n=$(( $(grep -c '^@inplace' ../arch2/tier.jl) + 3 ))
one() { i=$1; p=$2; [ $i = keep ] && export KEEP=$KEPT || export DROP=$i; case $p in containers) a="../chk1/first/containers ../../../arch2/tier.jl,trait.jl TraitCounters,TraitHeaps";; toml) a="../chk1/first/toml ../../../arch2/tier.jl,trait.jl TraitTOML";;
  stats) a="../chk1/first-r/stats ../../../arch2/tier.jl,trait.jl TraitStatistics";; esac
  timeout 900 $J --project=$LIB ../arch2/check.jl $a > $O/$p-$i 2>&1; }
export -f one; export J LIB
for i in $(seq 0 $n); do for p in containers toml stats; do echo $i $p; done; done | xargs -P ${JOBS:-15} -L 1 bash -c 'one $0 $1'
python3 - $O $n <<'PY' > logs/drop-$l.log
import sys,re
O,n=sys.argv[1],int(sys.argv[2]); rows=[x for x in open('../arch2/tier.jl') if x.startswith('@inplace')]+['Dict{K, V}()','NamedTuple{N}(t)','String(s)']
def rd(p,i):
    s=open(f'{O}/{p}-{i}').read(); return {tuple(l.split('\t')[k] for k in (1,3,4)) for l in s.split('\n') if l.startswith('V\t') and l.split('\t')[2]=='pass'}, len(re.findall('^MODULE',s,re.M))
b={p:rd(p,0) for p in ('containers','toml','stats')}
print('# row 0 is no row: all entered.', {p:len(b[p][0]) for p in b})
for i in range(1,n+1):
    out=[]
    for p in b:
        a,m=rd(p,i)
        if m!=b[p][1]: out.append(f'{p}: DID NOT RUN')
        elif b[p][0]-a: out.append(f'{p}: {len(b[p][0]-a)}')
    print(i,'\t','; '.join(out) or '-','\t',re.sub(r'^@inplace \w+ ','',rows[i-1].strip()))
PY
tail -n 80 logs/drop-$l.log; rm -rf $O
