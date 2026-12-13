#!/bin/bash
# Question 2 of the review: `using TraitWorld` timed by FT-T1's load.sh form and by E-531's w145/loads/load.jl, on the
# current heads (julia-next, TraitWorld's main tree), product setting, fresh processes, one depot of its own.
#     tools-local/onnode.sh -c 4 -t 0:20:00 -- bash <this> <tag>
H=$(cd "$(dirname "$0")" && pwd); W=/p/projects/coen/julia-trait-bound
source "$W/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
J=$W/julia-next/julia; LIB=$W/TraitWorld; export JULIA_DEPOT_PATH=$W/wt/gt42-depot-q2:$W/.julia-depot:
L=$H/logs/q2-$1.txt
echo "# q2 $1 $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) julia $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)') TraitWorld $(git -C $LIB rev-parse --short HEAD)" > $L
nice -n 10 $J --startup-file=no --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1   # warm-up: writes the image
F='t = time(); using TraitWorld; t = time() - t; print(round(t, digits = 3), " s; replays ", Int(ccall(:jl_membership_stat, Csize_t, (Cint,), 1)), "; threads ", Threads.nthreads())'
for i in 1 2 3; do echo "load.sh form, JULIA_NUM_THREADS=4: $(nice -n 10 $J --startup-file=no --project=$LIB -e "$F")" >> $L; done
for i in 1 2 3; do echo "load.sh form, -t 1: $(nice -n 10 $J --startup-file=no --history-file=no -t 1 --project=$LIB -e "$F")" >> $L; done
for i in 1 2 3; do echo "E-531 form (w145/loads/load.jl walk), -t 1: $(nice -n 10 $J --startup-file=no --history-file=no -t 1 --project=$LIB $W/experiments/implementation/w145/loads/load.jl walk TraitWorld | grep '^LOAD')" >> $L; done
echo "Dates alone: $(nice -n 10 $J --startup-file=no -t 1 --project=$LIB -e 't = time(); import Dates; print(round(time() - t, digits = 3), " s")')" >> $L
echo "Dates first, then TraitWorld: $(nice -n 10 $J --startup-file=no -t 1 --project=$LIB -e 'import Dates; t = time(); using TraitWorld; print(round(time() - t, digits = 3), " s")')" >> $L
echo "## @time_imports" >> $L
nice -n 10 $J --startup-file=no -t 1 --project=$LIB -e 'using InteractiveUtils; @time_imports using TraitWorld' >> $L 2>&1
echo "# after load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
