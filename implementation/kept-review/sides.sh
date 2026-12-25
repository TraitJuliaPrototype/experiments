# sides.sh <first seed> <seeds> <seeds a process> <processes> [edits]: does a kept answer equal the answer from nothing? The one command, with its seed and its count:
#     tools-local/onnode.sh -c 24 -- env ARM=stage bash <this directory>/sides.sh 1 300 2 24 [edits]
# ARM=stage|base selects the julia and the library (env.sh), JULIA_TREE and LIBRARY another's. Must print `VERDICT 0`; BREAK=notes is the control, which must not.
# Two processes a seed: one asks as a session does, the other keeps nothing from its first question on. Never both in one process: a question asked with `_KEEP_CHECKS[] = false`
# ends, when its own code is dropped, part of the kept code of a cycle and leaves the rest, a state that no session has (findings 954; order230.jl shows it).
# A seed whose process does not end in LIMIT seconds is left out, and counted ("seeds"): the generator makes some whose inference has no end on the base either.
P=$(cd $(dirname ${BASH_SOURCE[0]}) && pwd); export P ENDS LIMIT=${LIMIT:-150} W=$P/../../../${RV:-krv}-work/sides-${ARM}${JULIA_TREE:+-$(basename $JULIA_TREE)}${BREAK:+-$BREAK}-${5:-plain}; mkdir -p $W; rm -f $W/*
export N=$3 E=$5
one() { SIDE=$2 bash $P/run.sh sweep.jl $1 $N $E > $W/$2-$(printf %05d $1).txt 2>/dev/null; }; export -f one
for s in $(seq $1 $3 $(($1+$2-1))); do echo "$s keep"; echo "$s never"; done | xargs -P $4 -L1 bash -c 'one $0 $1'
cat $W/keep-*.txt > $W/keep.all; cat $W/never-*.txt > $W/never.all; python3 $P/sides.py $W/keep.all $W/never.all; grep -h ^ERROR $W/*.txt | sort | uniq -c | head
