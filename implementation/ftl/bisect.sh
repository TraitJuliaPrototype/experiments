#!/bin/bash
# FT-L item 3 (E-587): the walk's growth since E-531, bisected with E-531's library (TraitWorld 57879c3) held fixed.
# Checks out <commit> in wt/ftl-bisect (seeded from wt/w158-julia, bfaf484f55), builds it, and times `using TraitWorld`
# in 3 fresh processes after a warm-up that writes the image (load.sh's form), with the walk's counts.
#     tools-local/onnode.sh -c 32 -t 1:30:00 -- bash <this> <commit>
H=$(cd "$(dirname "$0")" && pwd); W=/p/projects/coen/julia-trait-bound
source "$W/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
C=$1; T=$W/wt/ftl-bisect; LIB=$W/wt/gt42-tw-57879c3; L=$H/logs/bisect.txt
git -C $T checkout -q --detach $C || { echo "$C: checkout failed" >> $L; exit 1; }
bash $W/tools-local/build.sh wt/ftl-bisect > $H/logs/bisect-build-$C.out 2>&1
grep -q "BUILD EXIT 0" $T/tw-build.log || { echo "$C: build failed" >> $L; exit 1; }
cp $T/tw-build.log $H/logs/bisect-build-$C.log
export JULIA_DEPOT_PATH=$W/wt/ftl-depot-bisect-$C:$W/.julia-depot:
J=$T/julia
v="julia $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>&1 | tail -1) TraitWorld $(git -C $LIB rev-parse --short HEAD)"
nice -n 10 timeout 900 $J --startup-file=no --project=$LIB -e 'using TraitWorld' > $H/logs/bisect-warm-$C.txt 2>&1 || { echo "$C: warm-up failed ($v)" >> $L; exit 1; }
JULIA_MEMBERSHIP_LOG=1 nice -n 10 $J --startup-file=no --project=$LIB -e 'using TraitWorld' 2> $H/logs/bisect-walk-$C.txt
F='t = time(); using TraitWorld; t = time() - t; st(i) = Int(ccall(:jl_membership_stat, Csize_t, (Cint,), i)); print(round(t, digits = 3), " s; declares ", st(0), " replays ", st(1), " visits ", st(2), " specs ", st(4), " caches ", st(5))'
for i in 1 2 3; do echo "$C ($v; $(hostname) load $(cut -d' ' -f1 /proc/loadavg)): $(nice -n 10 $J --startup-file=no --project=$LIB -e "$F" 2>&1 | tail -1)" >> $L; done
