#!/bin/bash
# session.sh [name] [strace]: the target session with `@schema` (sessions/schema.jl) typed at a real prompt (../sch/prompt.py): the sample
# file is gone before the builds. Then the two programs, each in a directory of its own, against the session: text, pictures, files that
# do not fit, no file. With `strace`, the files that the session and its builds' processes open.
source /p/projects/coen/julia-trait-bound/wt/sc2-exp/implementation/sc2/env.sh; N=${1:-session}; W=$TMPDIR/$N
rm -rf $W; mkdir -p $W/p/s $W/p/sample; cp $ROOT/work/*.csv $W/p/; cp ${INPUTS:-$S2/sessions/schema.jl} $W/inputs.jl; cd $W/p
strip() { sed 's/\x1b\[[0-9;?]*[a-zA-Z]//g; s/\r//g'; }
{ head_of; python3 $I/sch/prompt.py --log $W/out.txt --tsv $W/out.tsv $W/inputs.jl -- ${2:+strace -f -qq -e trace=open,openat -o $W/strace} $J --startup-file=no --banner=no --history-file=no --project=$WORK > /dev/null; echo "session exit $?"; cat $W/out.tsv
cat $W/out.txt | strip | cut -c1-300
[ -z "$2" ] || { echo "=== opened: visit1.csv, by process"; grep 'visit1.csv' $W/strace | sort | uniq -c; echo "processes: $(cut -d' ' -f1 $W/strace | sort -u | wc -l)"; }
[ -e small ] || exit 0
echo "=== quick against trimmed, each in a directory of its own"
for p in quick small; do mkdir -p $p.d; (cd $p.d; for f in visit2 sample/visit1 full wrong wrongtype none; do ../$p ../$f.csv; echo "exit $?"; [ $f = visit2 ] && cp hist.png h2.png && cp fit.png f2.png; done > out.txt 2>&1); done
cat quick.d/out.txt; cmp quick.d/out.txt small.d/out.txt && echo "text equal"
for x in hist fit; do cmp quick.d/$x.png small.d/$x.png && echo "$x.png equal"; done
for p in quick small; do cmp s/hist.png $p.d/h2.png && cmp s/fit.png $p.d/f2.png && echo "$p: pictures equal to the session's (visit2)"; done; } > $S2/logs/$N.log 2>&1
