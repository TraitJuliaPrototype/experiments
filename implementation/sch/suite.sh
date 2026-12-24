#!/bin/bash
# suite.sh <port> ...: the ports' own tests (Pkg.test) in this stage's root, into logs/suite-<port>.log
R=/p/projects/coen/julia-trait-bound; H=$R/wt/sch-exp/implementation/sch
for p in "$@"; do (cd $R/wt/sch-root/$p; { hostname; for r in TraitWorld $p; do echo "$r $(git -C $R/wt/sch-root/$r log -1 --format=%h)$(git -C $R/wt/sch-root/$r diff --quiet HEAD || echo +dirty)"; done
  PROJ=$R/wt/sch-root/$p $H/j.sh -e 'using Pkg; Pkg.test()'; echo "exit $?"; } > $H/logs/suite-$p.log 2>&1; tail -5 $H/logs/suite-$p.log | cut -c1-200) & done; wait
