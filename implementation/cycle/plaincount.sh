#!/bin/bash
# plain code's speed in the product setting: instructions a call of ../big/tails.jl's 13 programs, each alone (25 calls less 5, one process each, 3 runs), next and this stage: logs/plaincount.log.   tools-local/onnode.sh -c 10 -m 50G -t 1:00:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/plaincount.log; export H; f=$(mktemp); sed '/^for w in (w_typed/,$d' $H/../big/tails.jl > $f; echo 'w = getfield(Main, Symbol(ARGS[1])); w(); for _ in 1:parse(Int, ARGS[2]); w(); end' >> $f; export f
one() { export A=$1; source $H/common.sh; v=(); for n in 5 25; do o=$(mktemp); perf stat -x, -e instructions:u -o $o $J -t1 $f $2 $n > /dev/null 2>&1; v+=($(grep instr $o | cut -d, -f1)); rm $o; done; echo "$2	$1	$(( (v[1] - v[0]) / 20 ))"; }
export -f one; { for a in next cycle; do ( A=$a; source $H/common.sh; header ); done
for w in $(sed -n 's/^for w in (\(w_typed.*\))$/\1/p' $H/../big/tails.jl | tr -d ,); do for a in next cycle; do for i in 1 2 3; do echo $a $w; done; done; done | xargs -P 8 -L 1 bash -c 'one $0 $1' | sort; } > $L
awk -F'\t' 'NF == 3 {k = $1 FS $2; if (!(k in v) || $3 < v[k]) v[k] = $3; if ($3 > m[k]) m[k] = $3; n[$1]} END {for (k in n) {a = k FS "next"; b = k FS "cycle"; printf "SUM\t%s\tnext %d to %d\tcycle %d to %d\t%+.2f %%\n", k, v[a], m[a], v[b], m[b], 100 * (v[b] / v[a] - 1)}}' $L | sort >> $L; grep "SUM" $L; rm $f
