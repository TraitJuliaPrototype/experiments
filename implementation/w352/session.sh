#!/bin/bash
# w352 (E-706): the probe table of finding 352 on one julia tree and the library: each way of prog/p352.jl in a fresh
# process, then PkgW352 written to an image and loaded twice (its __init__ makes the first use).
#     tools-local/onnode.sh -c 4 -m 24G -t 0:45:00 -- bash <this> <label> <julia tree> <library tree> [way ...]
# Log: logs/p352-<label>.log (grep `p352: <way>:`). TRACE=1 adds the runtime's trace (JULIA_MEMBER_TRACE, a debugging
# build only) to logs/p352-<label>-trace-<way>.log.
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; shift 3; J=$T/julia
DEP=$R/wt/w352-depot/session-$label
export JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_PKG_OFFLINE=true
mkdir -p $H/logs; L=$H/logs/p352-$label.log
echo "# p352 $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null) library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)" > $L
nice -n 10 $J --startup-file=no --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
WAYS=${@:-thunk thunkfunc thunkspec thunkunboxed thunkconst thunkfunc2 thunkctl second direct directconst latest directctl init nspfirst dbgloop dbgloopnoinline dbgfunc dbgfunca dbgfuncthen dbgfunc2 dbgplain}
for w in $WAYS; do
  if [ $w = init ]; then
    P=$DEP/pkgs; rm -rf $P; mkdir -p $P; cp -r $H/prog/pkgs/PkgW352 $P/; ln -sfn $LIB $P/TraitWorld
    JULIA_LOAD_PATH=$P:@stdlib timeout 600 nice -n 10 $J --startup-file=no -e 'Base.require(Main, :PkgW352); println("p352: init: image written")' 2>&1 | grep -E '^p352|ERROR' | tail -3 >> $L
    for k in 1 2; do
      JULIA_MEMBER_CHECKS_REPORT=1 JULIA_LOAD_PATH=$P:@stdlib timeout 300 nice -n 10 $J --startup-file=no $H/prog/pkg352.jl 2>&1 | grep -E '^p352: |^member checks|ERROR' | cut -c1-900 >> $L
    done
  elif [ $w = nspfirst ]; then        # the review's case, as the review left it (two processes)
    for k in 1 2; do
      JULIA_MEMBER_CHECKS_REPORT=1 timeout 300 nice -n 10 $J --startup-file=no --project=$LIB $H/../w336-review/prog/nsp347.jl nspfirst 2>&1 | grep -E '^variants: nspfirst: [0-9r]|^member checks' | cut -c1-500 >> $L
    done
  elif [ ${w#dbg} != $w ]; then      # stage w336b's dbg/thunk.jl, its way after `dbg`
    JULIA_MEMBER_CHECKS_REPORT=1 timeout 300 nice -n 10 $J --startup-file=no --project=$LIB $H/../w336b/dbg/thunk.jl ${w#dbg} 2>&1 | grep -E '^thunk [a-z0-9]*:|^member checks|ERROR' | sed 's/^ERROR: LoadError: /thunk '"${w#dbg}"': uncaught /' | cut -c1-300 >> $L
  else
    if [ -n "${TRACE:-}" ]; then
      JULIA_MEMBER_TRACE=1 JULIA_MEMBER_CHECKS_REPORT=2 timeout 300 nice -n 10 $J --startup-file=no --project=$LIB $H/prog/p352.jl $w > $H/logs/p352-$label-trace-$w.log 2>&1
    fi
    JULIA_MEMBER_CHECKS_REPORT=1 timeout 300 nice -n 10 $J --startup-file=no --project=$LIB $H/prog/p352.jl $w 2>&1 | grep -E '^p352: |^member checks|ERROR' | head -6 | sed 's/^ERROR: LoadError: /p352: '"$w"': uncaught /' | cut -c1-900 >> $L
  fi
  echo "  exit ${PIPESTATUS[0]} ($w)" >> $L
done
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
