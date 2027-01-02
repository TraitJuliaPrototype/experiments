#!/bin/bash
# the stage's gates on one arm, a process each, its own exit status kept:   A=open tools-local/onnode.sh -c 12 -m 60G -- bash <this> [n450 …]      -> logs/gates-<label>.log
source "$(dirname "$0")/common.sh"; G=$(realpath $H/../gates); L=$H/logs/gates-${LABEL:-$A}.log; D=$(mktemp -d $TMPDIR/gates.XXXX); export J LIB D
$J --project=$LIB -e 'using TraitWorld'
one() { n=$(basename $1 .jl); $J --depwarn=no --project=$LIB $1 > $D/$n 2>&1; x=$?; echo "exit $x" >> $D/$n; }; export -f one
for g in ${@:-n450 n451 n452 n453 n454 n455 n456 n457 n458 n459}; do ls $G/${g}_*.jl; done | xargs -P ${SLURM_CPUS_PER_TASK:-4} -I{} bash -c 'one {}'
{ header; for f in $D/*; do echo "== $(basename $f)"; grep "^WRONG\|^exit\|: OK$\|FAILED\|^ERROR" $f | cut -c1-420; done; } > $L; rm -r $D; grep -c "^exit 0$" $L; grep "^==\|^exit\|^WRONG" $L | grep -B9 "exit [1-9]" | cut -c1-300
