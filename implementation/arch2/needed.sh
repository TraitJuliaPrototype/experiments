#!/bin/bash
# Which rows of the tier does a piece's end state need? The check again with one row left out at a time (DROP), then with only the needed ones (KEEP).
#     tools-local/onnode.sh -c 16 -m 90G -t 2:00:00 -- bash wt/arch2-exp/implementation/arch2/needed.sh <piece> <modules>
set -e; cd "$(dirname "$0")"; export SETTING=on; source common.sh; cd $AH; p=$1 m=$2; O=$AH/tmp-needed-$p; mkdir -p $O
SETTING=off bash -c "source common.sh; cd $AH; \$J --project=\$LIB rows.jl" > $O/rows
run() { timeout 900 $J --project=$LIB check.jl $p ../tier.jl,trait.jl $m 2>&1 | grep -a "^MODULE\|^V\|DECLERR\|LOADERR" > $O/$1; }; export -f run; export J LIB p m O
run all
seq 1 $(wc -l < $O/rows) | xargs -P ${JOBS:-15} -I{} bash -c 'grep -q ^MODULE $O/{} 2>/dev/null || DROP={} run {}'
passes() { grep -a -c "^V	[^	]*	pass" $1 || true; }
a=$(passes $O/all); need=
for i in $(seq 1 $(wc -l < $O/rows)); do n=$(passes $O/$i); [ $n -lt $a ] && need=$need,$i; echo "R	$i	$(( a - n ))	$(sed -n ${i}p $O/rows)"; done > $O/table
KEEP=${need#,} run keep
{ header; echo "sources $(git rev-parse --short HEAD)"; echo "all rows: $a pass; only the needed ones: $(passes $O/keep) pass; needed: ${need#,}"; echo "row, readings lost without it, the row"; cat $O/table; } > logs/needed-$p.log
sed -n 3p logs/needed-$p.log
