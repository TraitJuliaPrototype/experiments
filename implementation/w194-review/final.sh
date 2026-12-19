#!/bin/bash
# W-194 review (E-624): the last probes.
# - instances.jl again on the fix and on next, each line with whether it came from an image: the system image alone, and
#   after `using TraitWorld, TraitTables` (depots of instances.sh). Compared: instances_image_diff.txt.
# - the shape nsig of rshapes.jl (entered from a concrete caller) in processes of a trimmed build, fix, vanilla, next.
# - ../w194/p_fullytyped.jl (the stage's p6, not run by it): `fully_typed` at prog/tt8.jl and prog/tt.jl, fix and next,
#   under 4 GB and 180 s (../w194/guard.jl).
#     tools-local/onnode.sh -c 4 -m 24G -t 0:45:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true
P=$R/experiments/implementation/w156/env_demo
L=$H/logs/final.log; echo "# final $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg)" > $L
for t in "fix wt/w194-julia" "next julia-next"; do set -- $t; J=$R/$2/julia
  JULIA_DEPOT_PATH=$R/wt/w194-review-depot/img-$1:$R/.julia-depot: nice -n 10 timeout -s KILL 600 $J --startup-file=no $H/instances.jl $H/logs/img-$1-sys.txt >> $L 2>&1
  JULIA_DEPOT_PATH=$R/wt/w194-review-depot/img-$1:$R/.julia-depot: nice -n 10 timeout -s KILL 600 $J --startup-file=no --project=$P $H/instances.jl $H/logs/img-$1-tables.txt TraitWorld TraitTables >> $L 2>&1
done
cd $H/logs; export LC_ALL=C
for f in img-fix-sys img-next-sys img-fix-tables img-next-tables; do sed -E 's/#[0-9]+/#N/g' $f.txt | grep ' | image true$' | sort > $f.img; done
echo "from the system image: next $(wc -l < img-next-sys.img), fix $(wc -l < img-fix-sys.img); $(comm -23 img-next-sys.img img-fix-sys.img | wc -l) only on next, $(comm -13 img-next-sys.img img-fix-sys.img | wc -l) only on the fix; outside the compiler: $(comm -23 img-next-sys.img img-fix-sys.img | grep -vc 'Compiler') and $(comm -13 img-next-sys.img img-fix-sys.img | grep -vc 'Compiler')" >> $L
comm -13 img-fix-sys.img img-fix-tables.img > img-fix-added.img; comm -13 img-next-sys.img img-next-tables.img > img-next-added.img
echo "from the packages' images: next $(wc -l < img-next-added.img), fix $(wc -l < img-fix-added.img); $(comm -23 img-next-added.img img-fix-added.img | wc -l) only on next, $(comm -13 img-next-added.img img-fix-added.img | wc -l) only on the fix" >> $L
{ echo "== the system image, outside the compiler (< next, > fix)"; diff img-next-sys.img img-fix-sys.img | grep '^[<>]' | grep -v Compiler; echo "== the packages' images (< next, > fix)"; diff img-next-added.img img-fix-added.img | grep '^[<>]'; } > instances_image_diff.txt
gzip -f img-*.txt; rm -f img-*.img
cd $H
for t in "fix wt/w194-julia 90" "vanilla julia-vanilla 90" "next julia-next 60"; do set -- $t
  CLOSED=1 RLIMIT=$3 nice -n 10 $R/$2/julia --startup-file=no $H/probe_rshapes.jl $1-closed-nsig nsig >> $L 2>&1
done
for t in "fix wt/w194-julia" "next julia-next"; do set -- $t; J=$R/$2/julia
  echo "p_fullytyped $1 (julia $(git -C $R/$2 log -1 --format=%h)):" >> $L
  JULIA_DEPOT_PATH=$R/wt/w194-review-depot/$1:$R/.julia-depot: nice -n 10 $J --startup-file=no -e "
    include(\"$H/../w194/guard.jl\")
    status, peak, dt, out = guarded(\`$J --startup-file=no --project=$R/TraitWorld $H/../w194/p_fullytyped.jl\`; rss_mb = 4000, seconds = 180, log = \"$H/logs/p_fullytyped-$1.log\")
    println(\"  guard: \", status, \", \", round(dt, digits = 1), \" s, peak \", peak, \" MB\")" >> $L 2>&1
  cut -c1-220 $H/logs/p_fullytyped-$1.log | head -30 >> $L
done
cat $L
