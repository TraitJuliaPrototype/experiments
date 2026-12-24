#!/bin/bash
# comp: the whole test, on the library LIB (default wt/chk1-snap) and our julia JT; about 25 minutes. Another library or julia: other logs, by LOGS.
#   tools-local/onnode.sh -c 24 -m 120G -t 1:30:00 -- env LIB=<tree> LOGS=<dir> bash <this>
source "$(dirname "$0")/common.sh"; s() { echo; echo "######## $*"; }
python3 $H/changes.py > $LOGS/changes.txt
s "(a) the checks";                    bash $H/check.sh final
[ "$(grep -c "^MODULE" $LOGS/check-final.log)" = 6 ] || { echo "comp: not every package was checked ($LOGS/check-final.log); what follows would say nothing"; exit 1; }
s "(a) the assumptions";               ARMS=typed bash $H/arms.sh $H/assumed.jl > $LOGS/assumed.log 2>&1; grep "^FUNCTION\|^CHECK\|^TOTAL\|ERROR" $LOGS/assumed.log
s "(b) tests, pairs, program";         bash $H/same.sh
s "(b) the pairs from typed callers";  bash $H/callers.sh
s "(b) one call, in different orders"; ARMS=typed bash $H/arms.sh $H/order-run.jl none types fitted fitted-types linefit plus mean floats ownvec inferonly 2>&1 | grep "^CASE\|^AGAIN\|^ERROR" | cut -c1-400 | tee $LOGS/order-run.log | cut -c1-150
s "(b) kept verdicts by order";        bash $H/check-order.sh
s "(b) the whole check after a load";   ARMS=typed bash $H/arms.sh $H/recheck.jl none Uncertain Lab LateMember 2>&1 | grep "^RECHECK\|^   [a-z]\|^ERROR" | tee $LOGS/recheck.log | cut -c1-200
s "(b) what ends a kept verdict";       ( arm typed; for l in Uncertain Lab LateMember; do $J --project=$PROJ $H/member-ends.jl Numerics $l 2>&1; done ) > $LOGS/member-ends.log; grep "^ENDS\|^ERROR" $LOGS/member-ends.log
s "(c) the smallest programs of 662";   bash $H/pnb.sh; grep "^CASE" $LOGS/pass-not-build.log
s "(a) the traits' list";               bash $H/probe.sh floats; grep "^V" $LOGS/probe-floats.log | cut -f3 | sort | uniq -c
s "(c) what builds ahead";             ARMS=typed bash $H/arms.sh $H/ahead.jl > $LOGS/ahead.log 2>&1; grep "^AHEAD\|^PROGRAM\|^  [0-9]" $LOGS/ahead.log
s "(c) trimmed builds";                bash $H/trim.sh; PROG=$H/plain/closed.jl bash $H/trim.sh
s "(d) later packages";                bash $H/late.sh
s "(e) first result";                  bash $H/ttfx.sh
s "(e) loops";                         ARMS="typed plain vanilla" JOBS=1 bash $H/arms.sh $H/loops.jl 2>&1 | grep "^==\|^LOOP\|^ERROR" | tee $LOGS/loops.log
