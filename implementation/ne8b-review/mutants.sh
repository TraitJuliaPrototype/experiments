#!/bin/bash
# ne8b-review (E-769): the builder's table on an engine broken on purpose: one kind of kept question dropped (wt/ne8r-depot/mut/m-<kind>,
# copies of TraitWorld 1b654e2 with that one line changed).   mutants.sh <kind>…
H=$(cd "$(dirname "$0")" && pwd); W=$(cd $H/../../.. && pwd)
for k in "$@"; do OURS=1 LIB=$W/ne8r-depot/mut/m-$k bash $H/table.sh mut-$k > /dev/null 2>&1; done
