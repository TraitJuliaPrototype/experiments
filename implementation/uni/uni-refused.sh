#!/bin/bash
# calls_refused.jl, typed (with the other rule's answer) and plain on Julia 1.13.2: logs/calls-refused.log        tools-local/onnode.sh -c 2 -m 24G -t 20:00 -- <this>
source "$(dirname "$0")/common.sh"; T=$(mktemp -d)
( source $AH/comp.sh; ASK=1 $J --project=$PROJ $AH/calls_refused.jl > $T/typed 2> $T/err ) & ( source $AH/comp.sh; export DSUF=-uni; arm vanilla; $J --project=$PROJ $AH/calls_refused.jl > $T/plain 2>> $T/err2 ) & wait
{ header; echo "== entry, union, same or not, typed, the other rule, why, plain where it differs"; python3 - $T/typed $T/plain <<'P'
import sys
a,b=[{tuple(l.split('\t')[1:3]):l.rstrip('\n').split('\t')[3:] for l in open(f,errors='replace') if l.startswith('CALL\t')} for f in sys.argv[1:]]
for k in a: s=a[k][0]==b.get(k,[''])[0]; print('CALL',*k,'as plain' if s else 'DIFFERS',*a[k],*(() if s else ('plain: '+b.get(k,['none'])[0],)),sep='\t')
P
grep -a "^ERROR" $T/err $T/err2; } > $AH/logs/calls-refused.log; rm -rf $T
