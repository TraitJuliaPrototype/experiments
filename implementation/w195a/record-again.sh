#!/bin/bash
# W-195a: the record oracle of the full and the quick run again, after the oracle leaves out Base's code specialized for
# the oracle itself (a closure of RecordCode in the instance's signature); then the discrimination (disc.sh).
R=/p/projects/coen/julia-trait-bound; H=$R/wt/w195a-exp/tools/oracles; O=$R/wt/w195a-exp/implementation/w195a/runs
for l in full2-next quick-next; do
  mkdir -p $O/superseded/$l-record-first; mv $O/$l/record.* $O/superseded/$l-record-first/ 2>/dev/null
  OUT=$O/$l DEPOT=wt/w195a-depot-next ORACLES_LOCAL=1 bash $H/oracles.sh julia-next $l record > /dev/null 2>&1
  python3 -I $H/verdict.py $O/$l $H/known.txt $(test $l = quick-next && echo corpus gates record || echo corpus gates lib suites mbuilds base scan record) > $O/$l/verdicts.txt
done
bash $R/wt/w195a-exp/implementation/w195a/disc.sh
