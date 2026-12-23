#!/bin/bash
# Which lines of the engine (`src/bounds.jl`) run at the stand-ins, which at members: line coverage, a trace file per process, in $DB/cov.
#     tools-local/onnode.sh -c 24 -m 120G -t 3:00:00 -- bash wt/arch2-exp/implementation/arch2/cov.sh <first|all>
cd "$(dirname "$0")"; export SETTING=on; source common.sh; cd $AH; C=$DB/cov; mkdir -p $C
export C J LIB AH
# (at members: the engine switched off while the modules load, whose ends it would check at the stand-ins)
run() { l=$1 d=$2; shift 2; [ ${l%%-*} = members ] && { f=$1; shift; set -- -e "using TraitWorld; TraitWorld.bounds_engine!(false); include(joinpath(pwd(), \"$f\"))" "$@"; }; [ -s $C/$l.done ] && return; ( cd $d; timeout 2400 $J --code-coverage=@$LIB/src/bounds.jl --code-coverage=$C/$l.info --project=$LIB "$@" > $C/$l.out 2>&1; echo "exit $?" > $C/$l.done ); }; export -f run
T=../tier.jl,trait.jl
jobs() {
  echo "bound-stats $AH check.jl stats $T TraitDatum,TraitStatistics"
  [ "$1" = first ] && return
  echo "bound-containers $AH check.jl containers $T TraitCounters,TraitHeaps"
  echo "bound-toml $AH check.jl toml $T TraitTOMLValue,TraitTOML"
  echo "bound-asis-containers $AH check.jl containers asis.jl DataStructures"; echo "bound-asis-toml $AH check.jl toml asis.jl TOMLHost.Printer"; echo "bound-asis-stats $AH check.jl stats asis.jl Statistics"
  echo "members-containers $AH members.jl containers $T,plain.jl TraitCounters,TraitHeaps containers/instances-end.txt"
  echo "members-toml $AH members.jl toml $T,plain.jl TraitTOMLValue,TraitTOML,TOMLPrinter toml/instances-end.txt"
  echo "members-stats $AH members.jl stats $T,plain.jl TraitDatum,TraitStatistics stats/instances-r7.txt"
  echo "members-asis-containers $AH members.jl containers asis.jl DataStructures containers/instances-asis.txt"
  echo "members-asis-toml $AH members.jl toml asis.jl TOMLHost.Printer toml/instances-asis.txt"
  echo "members-asis-stats $AH members.jl stats asis.jl Statistics stats/instances-asis.txt"
  for r in $(python3 -I -c "import re;s=open('../arch/rows.jl').read();print(*[m[1] or m[0] for m in re.findall(r'^\((?:file = \"(\w+)\"|id = \"(\w+)\")',s,re.M)])"); do
    echo "bound-row-$r $AH/../arch rowrun.jl $r bad engine"; echo "members-row-$r $AH/../arch rowrun.jl $r bad members"; done
}
jobs $1 | xargs -P ${JOBS:-22} -L1 bash -c 'run "$@"' _
