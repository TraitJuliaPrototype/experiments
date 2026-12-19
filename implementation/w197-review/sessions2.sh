#!/bin/bash
R=/p/projects/coen/julia-trait-bound; cd $R; source env.sh >/dev/null 2>&1
H=$R/wt/w197-review-exp/implementation/w197-review
for spec in fix:wt/w197-julia:wt/w197-tw next:julia-next:TraitWorld; do
  IFS=: read label T LIB <<< "$spec"
  export JULIA_DEPOT_PATH=$R/wt/w197-review-depot/checks-$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
  L=$H/logs/sessions2-$label.log
  echo "# sessions2 $label $(date -Is) $(hostname) | julia $T built $($R/$T/julia --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)') library $LIB $(git -C $R/$LIB log -1 --format=%h)" > $L
  timeout 600 $R/$T/julia --startup-file=no --project=$R/$LIB $H/prog/boxsession2.jl 2>&1 | cut -c1-1000 >> $L
  echo "exit $?" >> $L
done
