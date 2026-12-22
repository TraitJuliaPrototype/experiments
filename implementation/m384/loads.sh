#!/bin/bash
# The load of the images cores.sh wrote (engine off; the last ones, written by a process that checked them, and TraitWorld's,
# with no stand-in), the two trees in turn on one node: tools-local/onnode.sh -c 4 -t 30:00 -m 16G -- bash wt/m384-exp/implementation/m384/loads.sh
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$(cd "$H/../../../.." && pwd); source $R/env.sh > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true JULIA_LOAD_PATH="@:@stdlib"
{ echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is)"
  for i in 0 1 2 3 4 5 6 7; do for t in next:julia-next fix:wt/m384-julia; do
    JULIA_DEPOT_PATH=$R/wt/m384-depot-cores-${t%%:*}-off:$R/.julia-depot: $R/${t#*:}/usr/bin/julia --startup-file=no --project=$H/env -e 'a = @elapsed using TraitWorld; b = @elapsed using ODECore; println(ARGS[1], " ", round(1000a; digits = 1), " ", round(1000b; digits = 1))' ${t%%:*} | sed "s/^/$([ $i = 0 ] && echo warmup || echo run) /"
  done; done | tee $H/logs/loads.tmp; echo "medians (ms), TraitWorld and ODECore:"
  for t in next fix; do echo "$t $(grep "^run $t" $H/logs/loads.tmp | awk '{print $3}' | sort -n | sed -n 4p) $(grep "^run $t" $H/logs/loads.tmp | awk '{print $4}' | sort -n | sed -n 4p)"; done; } > $H/logs/loads.log 2>&1; rm -f $H/logs/loads.tmp
