#!/bin/bash
# W-194 review (E-624, items 1 and 4): the shapes of rshapes.jl in processes of a trimmed build (CLOSED=1) on the fix,
# vanilla and next; open issue 305 (../w194/pattern/p_member.jl, `use(GW(1))`) on the fix and next under 4 GB and
# 60 s; open issue 306 (the shape `closure` of ../w194/shapes.jl) on vanilla under 3 GB and 60 s.
#     tools-local/onnode.sh -c 4 -m 16G -t 0:50:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
for t in "fix wt/w194-julia 90" "vanilla julia-vanilla 90" "next julia-next 60"; do set -- $t
  CLOSED=1 RLIMIT=$3 nice -n 10 $R/$2/julia --startup-file=no $H/probe_rshapes.jl $1-closed > $H/logs/rshapes-$1-closed.log 2>&1
  cat $H/logs/rshapes-$1-closed.log
done
L=$H/logs/confirm.log; echo "# confirm $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg)" > $L
for t in "fix wt/w194-julia" "next julia-next"; do set -- $t; J=$R/$2/julia
  export JULIA_DEPOT_PATH=$R/wt/w194-review-depot/$1:$R/.julia-depot: JULIA_PKG_OFFLINE=true
  nice -n 10 $J --startup-file=no -e "
    include(\"$H/../w194/guard.jl\")
    status, peak, dt, out = guarded(\`$J -t 2 --startup-file=no --project=$R/TraitWorld $H/../w194/pattern/p_member.jl\`; rss_mb = 4000, seconds = 60, log = \"$H/logs/p_member-$1.log\")
    n = maximum((parse(Int, m[1]) for m in eachmatch(r\"(?m)^  check ([0-9]+):\", out)); init = 0)
    println(\"$1 p_member (julia $(git -C $R/$2 log -1 --format=%h)): \", status, \", \", round(dt, digits = 1), \" s, peak \", peak, \" MB; checks traced up to \", n, \"; returned: \", occursin(\"use(GW(1)) =\", out))" >> $L 2>&1
done
unset JULIA_DEPOT_PATH; source "$R/env.sh" > /dev/null 2>&1
nice -n 10 $R/julia-vanilla/julia --startup-file=no -e "
  include(\"$H/../w194/guard.jl\")
  J = joinpath(Sys.BINDIR, Base.julia_exename())
  for mode in (\"\", \"trim\")
    status, peak, dt, out = guarded(\`\$J --startup-file=no $H/../w194/shapes.jl closure \$mode\`; rss_mb = 3000, seconds = 60)
    println(\"vanilla closure \", isempty(mode) ? \"plain\" : mode, \" (julia \", Base.GIT_VERSION_INFO.commit_short, \"): \", status, \", \", round(dt, digits = 1), \" s, peak \", peak, \" MB\")
  end" >> $L 2>&1
cat $L
