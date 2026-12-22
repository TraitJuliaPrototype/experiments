#!/bin/bash
# ne8-review (E-762): a dependency in another version. RDep 0.1.0 and its dependent RCt in one environment; a second
# environment, the same depot, with RDep 0.2.0 (the same UUID, another directory, `TAG = "s"`), under which a fresh check
# refuses RCt; a third with 0.2.0 where `TAG = 2`.    tools-local/onnode.sh -c 4 -m 24G -- bash <this> <label>
source "$(dirname "$0")/common.sh"; label=$1; D=$DB/ver-$label; rm -rf $D; mkdir -p $D
python3 $H/mkpkgs.py $D/p1 > /dev/null
for v in 2 3; do cp -r $D/p1/RDep $D/RDep$v; sed -i 's/version = .*/version = "0.2.0"/' $D/RDep$v/Project.toml; done
sed -i 's/const TAG = 1/const TAG = "s"/' $D/RDep2/src/RDep.jl; sed -i 's/const TAG = 1/const TAG = 2/' $D/RDep3/src/RDep.jl
export JULIA_DEPOT_PATH=$D/depot:$DEPOT:$R/.julia-depot:
{ header
  $J -e 'println("")' > /dev/null
  for e in 1 2 3; do d=$D/p1/RDep; [ $e != 1 ] && d=$D/RDep$e
    $J --project=$D/env$e -e "using Pkg; Pkg.develop([PackageSpec(path=\"$LIB\"), PackageSpec(path=\"$d\"), PackageSpec(path=\"$D/p1/RCt\")])" > $D/pkg$e.log 2>&1; done
  for e in 1 1 2 3 1; do echo "== environment $e (RDep $(sed -n 's/version = //p' $([ $e = 1 ] && echo $D/p1/RDep || echo $D/RDep$e)/Project.toml))"
    $J --project=$D/env$e -e 'using TraitWorld; print("the image of RCt serves: ", Base.isprecompiled(Base.identify_package("RCt")), "; "); ok = try @eval using RDep, RCt; true catch; false end
      if ok; r = try include_string(Main, "module D\nusing TraitWorld, RCt\n@enforce_fully_typed @trait_module\nexport d\nd(x::Int)::Int = e(x)\nend"); "ACCEPTED" catch; "REFUSED" end; println("RCt loaded, the dependent ", r, ", ", TraitWorld.Bounds.RECHECKED[], " again") else println("RCt refused at its check") end' 2>&1 | grep serves
  done; } | tee $H/logs/ver-$label.log
