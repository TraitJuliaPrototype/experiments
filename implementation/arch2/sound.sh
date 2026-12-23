#!/bin/bash
# the soundness of the tier's rows, a process per function, side by side: sound.sh <label> [functions…]; one log: logs/sound-<label>.log
#     tools-local/onnode.sh -c 16 -m 80G -t 2:00:00 -- bash wt/arch2-exp/implementation/arch2/sound.sh <label>
set -e; cd "$(dirname "$0")"; export SETTING=off; source common.sh; cd $AH; label=$1; shift; O=$AH/tmp-sound-$label; mkdir -p $O
[ $# -gt 0 ] || set -- $(grep -v '^#' tier.jl | grep -oP '^@inplace \w+ [\w.]+ (\(\S+\)|[\w!]+)(?=\()|^push!\(CTORS, \(:\w+, \K\w+' | awk '{print $NF}' | tr -d '()' | sort -u)
echo "$@" | tr ' ' '\n' | xargs -P ${JOBS:-14} -d '\n' -I{} bash -c 'n=$(echo "{}" | od -An -tx1 | tr -d " \n"); f='$O'/$n; grep -q "^T	" $f 2>/dev/null || { timeout 6000 '"$J --project=$LIB"' sound.jl "{}" > $f 2>&1 || echo "FAILED	{}	exit $?" >> $f; }' || true
{ header; echo "sources $(git rev-parse --short HEAD)"; cat $O/*; } > logs/sound-$label.log
grep -c '^T	' logs/sound-$label.log; grep '^FAILED' logs/sound-$label.log || true
