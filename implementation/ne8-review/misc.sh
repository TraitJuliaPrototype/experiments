#!/bin/bash
# ne8-review (E-765): the interrupted re-check, and the entry at a trait whose member's own method breaks it (box.jl), with
# the stage and the library before it.    tools-local/onnode.sh -c 4 -m 24G -- bash <this> <label>    (after probe.sh)
H=$(cd "$(dirname "$0")" && pwd)
for v in ne8 ne7; do ( python3 $H/mkpkgs.py $H/../../../ne8r-depot/pkgs > /dev/null; export LIB=$H/../../../$v-tw ARM=misc-$v; source $H/common.sh; header; E=$DB/env-$ARM; mkdir -p $E
  $J --project=$E -e "using Pkg; Pkg.develop([PackageSpec(path=\"$LIB\"); [PackageSpec(path=joinpath(\"$DB/pkgs\", p)) for p in (\"RDep\", \"RC2\", \"RC3c\", \"RBox\")]])" > $DB/$ARM.log 2>&1 || tail -3 $DB/$ARM.log
  export JULIA_DEPOT_PATH=$DB/pkg-$ARM:$DEPOT:$R/.julia-depot:
  $J --project=$E -e 'using RC3c, RBox; ' 2>&1 | head -5
  [ $v = ne8 ] && { echo "== interrupt"; for a in 0 1 2; do echo "at $a"; $J --project=$E $H/interrupt.jl $a 2>&1 | cut -c1-420; done; }
  echo "== box"; $J --project=$E $H/box.jl 2>&1 | cut -c1-300 ); done | tee $H/logs/misc-$1.log
