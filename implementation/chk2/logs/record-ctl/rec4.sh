R=/p/projects/coen/julia-trait-bound; cd $R/wt/chk2-root; source env.sh >/dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true TW_ROOT=$PWD
for x in new:TraitWorld base:wt/ops-tw; do
  n=${x%%:*}; l=${x##*:}
  for k in 1 2; do
    ( export LIB=$(cd $l && pwd) JULIA_DEPOT_PATH=$R/wt/chk2-orc-depot-rec$n$k:$R/.julia-depot:
      bash wt/chk2-exp/tools/oracles/record.sh wt/ops-julia2 $R/wt/chk2-tmp/rec4/$n$k corpus > $R/wt/chk2-tmp/rec4-$n$k.log 2>&1 ) &
  done
done; wait; echo done
