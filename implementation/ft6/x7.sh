#!/bin/bash
# X-7 (README): the calls left in Base that fully typed code reaches, by the build's check, on the demonstrators'
# programs (env_demo: W-134's demo environment with the FT-6 library), the forks' two programs (../ft3/env_forks) and
# Base's public functions at stand-ins; then the ranking (x7rank.py). One process each, on a compute node:
#     tools-local/onnode.sh -c 8 -t 2:00:00 -- bash experiments/implementation/ft6/x7.sh <tag> [which…]
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); U=$R/experiments/implementation
source "$R/env.sh" > /dev/null 2>&1
export JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=0 JULIA_DEPOT_PATH=$R/wt/ft3-depot:$TW_ROOT/.julia-depot:
export VERIFY=0 TABLE_PLAIN=0 REPORT_PLAIN=0 ODE_PLAIN=0
J=$R/wt/ft3-julia/julia; tag=$1; shift
which=${*:-standins table plot report ode ode_cb csvdf city_report}
log=$H/logs/x7-$tag.log
echo "# X-7 $tag $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $(git -C $R/wt/ft3-julia log -1 --format=%h) tw $(git -C $R/wt/ft3-tw log -1 --format=%h)" >> "$log"
for w in $which; do
  case $w in
    standins) nice -n 10 $J --startup-file=no --project=$H/env_demo $H/x7.jl standins "$tag-standins" >> "$log" 2>&1 ;;
    table|plot|report|ode) nice -n 10 $J --startup-file=no --project=$H/env_demo $H/x7.jl program "$tag-$w" $U/w135/apps/$w.jl >> "$log" 2>&1 ;;
    ode_cb) nice -n 10 $J --startup-file=no --project=$H/env_demo $H/x7.jl program "$tag-$w" $U/w158/port/apps/ode_cb.jl >> "$log" 2>&1 ;;
    csvdf|city_report) nice -n 10 $J --startup-file=no --project=$U/ft3/env_forks $H/x7.jl program "$tag-$w" $U/e566/prog/$w.jl >> "$log" 2>&1 ;;
  esac
  echo "# $w exit $? $(date -Is)" >> "$log"
done
python3 $H/x7rank.py $H/logs/x7-$tag-*.tsv > $H/logs/x7-$tag-rank.txt
cat $H/logs/x7-$tag-rank.txt | head -60
