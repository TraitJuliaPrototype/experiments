#!/bin/bash
# the passing entries called at unions: logs/calls-ports.log, logs/calls-comp.log (typed against plain on Julia 1.13.2).      tools-local/onnode.sh -c 4 -m 40G -t 40:00 -- <this>
source "$(dirname "$0")/common.sh"; T=$(mktemp -d)
{ header; $J --project=$ROOT/work $AH/calls_ports.jl; } > $AH/logs/calls-ports.log 2>&1 &
( source $AH/comp.sh; $J --project=$PROJ $AH/calls_comp.jl > $T/typed 2>&1 ) & ( source $AH/comp.sh; export DSUF=-uni; arm vanilla; $J --project=$PROJ $AH/calls_comp.jl > $T/plain 2>&1 ) & wait
{ header; echo "== rows: entry, union, same or not, typed, plain where it differs"; python3 - $T/typed $T/plain <<'P'
import sys
a,b=[{tuple(l.split('\t')[1:3]):l.rstrip('\n').split('\t')[3] for l in open(f,errors='replace') if l.startswith('CALL\t')} for f in sys.argv[1:]]
for k in a: print('CALL',*k,'as plain' if a[k]==b.get(k) else 'DIFFERS',a[k],*(() if a[k]==b.get(k) else ('plain: '+str(b.get(k)),)),sep='\t')
print('ROWS',len(a),'plain',len(b),'same',sum(a[k]==b.get(k) for k in a))
P
grep -av "^CALL" $T/typed $T/plain | head -20; } > $AH/logs/calls-comp.log; rm -rf $T
