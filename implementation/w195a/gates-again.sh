#!/bin/bash
# W-195a: the gates oracle of the full and the quick run again, after the fix of the stage gates' list (a line with a
# trailing blank, which xargs -L joined with the next: 7 of the 9 stage gates did not run); then each run's verdicts.
R=/p/projects/coen/julia-trait-bound; H=$R/wt/w195a-exp/tools/oracles; O=$R/wt/w195a-exp/implementation/w195a/runs
for l in full2-next quick-next; do
  OUT=$O/$l DEPOT=wt/w195a-depot-next ORACLES_LOCAL=1 bash $H/oracles.sh julia-next $l gates > /dev/null 2>&1
  python3 -I $H/verdict.py $O/$l $H/known.txt $(test $l = quick-next && echo corpus gates record || echo corpus gates lib suites mbuilds base scan record) > $O/$l/verdicts.txt
done
