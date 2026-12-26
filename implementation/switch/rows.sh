#!/bin/bash
# the must-refuse corpus, engine on (or ENGINE=off), a process per row, JOBS at a time. logs/rows-<label>.log; a table of verdicts in logs/rows-<label>.txt
#     [STAGE=base] tools-local/onnode.sh -c 24 -m 90G -t 1:00:00 -- env JOBS=22 bash <this> <label> [row prefixes…]
source "$(dirname "$0")/common.sh"; l=$1; shift; D=${ROWS:-$I/must-refuse/rows}; o=$AH/logs/rows-$l.log; T=$TMPDIR/rows-$l; rm -rf $T; mkdir -p $T; export T D AH I J LIB
if [ $# -gt 0 ]; then files=$(for x in "$@"; do ls $D/$x*.jl; done | sort -u); else files=$(ls $D/*.jl | sort); fi
$J --project=$LIB -e 'using TraitWorld; println("engine compiled in: ", isdefined(TraitWorld, :Bounds))' > $T/library 2>&1
run() { xargs -r -P ${JOBS:-22} -I{} bash -c 'b=$(basename {}); CORPUS_QUIET=1 CORPUS_DIR=$D timeout 900 $J --project=$LIB '"${RUNNER:-$I/ne6/corpus.jl}"' -v {} > $T/$b.out 2>&1; echo "exit $?" >> $T/$b.out'; }
silent() { for f in $files; do grep -qE '^[A-Z][A-Za-z0-9-]* .* must (refuse|report|pass) ' $T/$(basename $f).out || echo $f; done; }
echo "$files" | run; again=$(silent)       # (a row whose output holds no verdict line, a process that ended with 0 among them, is run once more, and named)
[ -n "$again" ] && { echo "RUN AGAIN: $(for f in $again; do echo "$(basename $f) ($(tail -n 1 $T/$(basename $f).out))"; done | tr '\n' ' ')"; echo "$again" | run; } | tee $T/again
{ header; tail -1 $T/library; cat $T/again 2>/dev/null; for f in $files; do grep -v '^exit 0$\|^\s*$\|^┌\|^│\|^└\|^must-refuse\|^rows:' $T/$(basename $f).out; done; } | cut -c1-900 > $o
grep -E ' must (refuse|report|pass) ' $o | awk '{v = / XFAIL / || / XFAIL \(/ ? "XFAIL" : / PASS / ? "PASS" : "FAIL"; print $1, v}' > ${o%.log}.txt
for f in $files; do grep -qE ' must (refuse|report|pass) ' $T/$(basename $f).out || echo "NO VERDICT $(basename $f): $(tail -n 2 $T/$(basename $f).out | tr '\n' ' ' | cut -c1-300)"; done | tee -a $o
{ echo "rows: $(grep -c " PASS$" ${o%.log}.txt) of $(echo "$files" | wc -l) pass; $(grep -c XFAIL ${o%.log}.txt) expected failures; FAIL: $(grep " FAIL$" ${o%.log}.txt | cut -d' ' -f1 | tr '\n' ' ')"
  echo "the engine's own errors: $(grep -lE 'the pass raised|workload failed' $T/*.out | xargs -r -n1 basename | tr '\n' ' ')"; echo "tripwire hits: $(grep -c '^  tripwire hit' $o)"; echo "load after $(cut -d' ' -f1-3 /proc/loadavg)"; } | tee -a $o; rm -rf $T
