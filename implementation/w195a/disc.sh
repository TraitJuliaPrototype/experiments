#!/bin/bash
# W-195a (E-632): the record oracle's discrimination, the final tool: the probes of open issues 294 and 296 on julia f294
# 5ea522da68 (wt/f294-julia-b, the first version of 294's rule) and on next b56b254372; the verdicts against known.txt.
R=/p/projects/coen/julia-trait-bound; H=$R/wt/w195a-exp/tools/oracles; O=$R/wt/w195a-exp/implementation/w195a/runs
for t in wt/f294-julia-b:disc2-f294b:w195a-depot-f294b julia-next:disc2-next:w195a-depot-next; do
  IFS=: read tree l dep <<< "$t"
  rm -rf $O/$l
  RECORD_CASES="f294-p1b f294-p2 f294-p6b f294-p7" OUT=$O/$l DEPOT=wt/$dep ORACLES_LOCAL=1 bash $H/oracles.sh $tree $l record > /dev/null 2>&1
done
