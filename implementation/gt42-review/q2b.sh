#!/bin/bash
# Question 2, where the library's load grew: `using TraitWorld` (load.sh's form, 3 fresh processes after a warm-up that
# writes the image) on builds of the stages between E-531 and FT-T1, each with its stage's TraitWorld and a depot of
# its own. The pairs are the stage trees as they stand in wt/ (a tree's HEAD may be past its binary's build).
#     tools-local/onnode.sh -c 4 -t 0:40:00 -- bash <this> <tag>
H=$(cd "$(dirname "$0")" && pwd); W=/p/projects/coen/julia-trait-bound
source "$W/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
L=$H/logs/q2b-$1.txt; echo "# q2b $1 $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg)" > $L
F='t = time(); using TraitWorld; t = time() - t; print(round(t, digits = 3), " s; replays ", Int(ccall(:jl_membership_stat, Csize_t, (Cint,), 1)))'
for pair in ${PAIRS:-w158-julia:gt42-tw-57879c3 ft1-julia:ft1-tw ft3-julia:ft3-tw fts1-julia:fts1-tw fts3-julia:fts3-tw}; do
  J=$W/wt/${pair%%:*}/julia; [ ${pair%%:*} = julia-next ] && J=$W/julia-next/julia; LIB=$W/wt/${pair##*:}; export JULIA_DEPOT_PATH=$W/wt/gt42-depot-q2b-${pair%%:*}:$W/.julia-depot:
  v="julia $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>&1 | tail -1) TraitWorld $(git -C $LIB rev-parse --short HEAD)"
  nice -n 10 timeout 900 $J --startup-file=no --project=$LIB -e 'using TraitWorld' > $H/logs/q2b-$1-${pair%%:*}-warm.txt 2>&1 || { echo "$pair: warm-up failed ($v)" >> $L; continue; }
  for i in 1 2 3; do echo "$pair ($v): $(nice -n 10 $J --startup-file=no --project=$LIB -e "$F" 2>&1 | tail -1)" >> $L; done
done
echo "# after load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L; cat $L
