#!/bin/bash
# ne10 (E-900): every program of the attacks, the stage's and its review's, with this stage's library: attack.jl, second.jl, and
# ../ne9-review's sampled, more, raise, consts, kw, recheck to recheck5 and notes; gates n170 and n185. Their logs here, <program>-<label>-<library>.log.
#     [LIBS="ne10-tw ne10-base"] tools-local/onnode.sh -c 10 -m 40G -t 40:00 -- bash wt/ne10-exp/implementation/ne10/probes.sh <label>
#     FUZZ=1 …  -c 16 -m 60G : ../ne9-review/fuzz.jl instead
HH=$(cd "$(dirname "$0")" && pwd); W=$(cd "$HH/../../.." && pwd); l=$1; export HOME=${HOME:-$W} JT=${JT:-$W/m391r-julia} DB=$W/ne10-depot/probe LIBS=${LIBS:-ne10-tw}
V=$HH/../ne9-review
for L in $LIBS; do ( export LIB=$W/$L; source $HH/../ne8b/common.sh; $J --project=$LIB -e 'using TraitWorld' ); done
if [ -n "${FUZZ:-}" ]; then P=12 bash $V/fuzz.sh $l; mv $V/logs/fuzz-$l-* $HH/logs/; grep -h "^WRONG\|^fuzz" $HH/logs/fuzz-$l-*.log | cut -c1-200; exit; fi
for f in sampled more raise consts kw recheck recheck2 recheck3 recheck4 recheck5; do bash $V/run.sh $f $l > /dev/null 2>&1 & done
bash $HH/attack.sh $l > /dev/null 2>&1 & bash $HH/second.sh $l > /dev/null 2>&1 &
for L in $LIBS; do LIB=$W/$L bash $V/one.sh notes.jl $l > /dev/null 2>&1 &
  ( export LIB=$W/$L; source $HH/../ne8b/common.sh; header; for g in n170_bounds_asks_noted n185_bounds_notes_by_constants; do $J --project=$LIB $HH/../gates/$g.jl; done ) > $HH/logs/gates-$l-$L.log 2>&1 & done
wait; for f in sampled more raise consts kw recheck recheck2 recheck3 recheck4 recheck5 notes; do mv $V/logs/$f-$l-*.log $HH/logs/; done
cd $HH/logs; grep -H "WRONG\|false ref\|^total\|^attack\|^n1[78]" {sampled,more,raise,consts,kw,recheck,recheck2,recheck3,recheck4,recheck5,attack,second,gates}-$l-*.log | cut -c1-330
