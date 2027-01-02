#!/bin/bash
# rules.jl held to the Lean model: the cases in both, compared.   tools-local/onnode.sh -c 8 -m 32G -- bash <this>  > logs/cases.log
source "$(dirname "$0")/common.sh"; header; O=$S/cases; mkdir -p $O
$J --project=$LIB $H/cases.jl 2> $O/build.err | grep ^CASE > $O/build.txt
( source $H/../../formal/env.sh; cd $H/../../formal && lake build Formal > $O/lake.log 2>&1; tail -1 $O/lake.log; lake env lean $H/Cases.lean | grep ^CASE > $O/model.txt )
python3 -I - $O/model.txt $O/build.txt <<'PY'
import sys
a, b = ({tuple(l.rstrip('\n').split('\t')[1:3]): l.rstrip('\n').split('\t')[3] for l in open(f)} for f in sys.argv[1:3])
rules = ['today', 'B', 'C', 'Ci', 'S', 'O']; names = list(dict.fromkeys(k[0] for k in a)); bad = 0
print('The model (and, where it differs, the build\'s side):\n\n| case | ' + ' | '.join(rules) + ' |\n|---' * 1 + '|---' * len(rules) + '|')
for n in names:
    row = []
    for r in rules:
        x, y = a.get((n, r), '?'), b.get((n, r), '?'); bad += x != y; row.append(x if x == y else f'**{x}, here {y}**')
    print(f'| {n} | ' + ' | '.join(row) + ' |')
print(f'\n{len(a)} answers of the model, {len(b)} of rules.jl, {bad} differ')
PY
tail -n 3 $O/build.err
