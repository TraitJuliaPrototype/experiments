#!/bin/bash
# FT-L item 3 (E-587): the load's cut on ftl-load, with and without (jl_set_membership_activation_cut: 3 both parts,
# 2 the image's sets only, 1 the repeats only, 0 none): `using TraitWorld` in fresh processes, the walk's counts and the
# invalidated instances under each; the per-replay log under 3. One job.
#     tools-local/onnode.sh -c 4 -t 0:40:00 -- bash <this> <label> [julia tree] [TraitWorld tree]
H=$(cd "$(dirname "$0")" && pwd); W=/p/projects/coen/julia-trait-bound
source "$W/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
LBL=$1; T=${2:-wt/ftl-load-julia}; J=$W/$T/julia; LIB=$W/${3:-wt/ftl-tw}
export JULIA_DEPOT_PATH=$W/wt/ftl-depot-cmp-$1:$W/.julia-depot:
L=$H/logs/cmp-$1.txt
echo "# cmp $1 $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) julia $T $(git -C $W/$T rev-parse --short=10 HEAD)$(git -C $W/$T diff --quiet || echo +dirty) TraitWorld $(git -C $LIB rev-parse --short HEAD); product, strict off, threads $JULIA_NUM_THREADS" > $L
nice -n 10 $J --startup-file=no --project=$LIB -e 'using TraitWorld' > $H/logs/cmp-$LBL-warm.txt 2>&1 || echo "warm-up failed" >> $L
JULIA_MEMBERSHIP_REPLAY_LOG=1 JULIA_MEMBERSHIP_LOG=1 nice -n 10 $J --startup-file=no --project=$LIB -e 'using TraitWorld' 2> $H/logs/replay-$1.log
F='haskey(ENV, "FTL_CUT") && ccall(:jl_set_membership_activation_cut, Cint, (Cint,), parse(Int, ENV["FTL_CUT"])); t = time(); using TraitWorld; t = time() - t; st(i) = Int(ccall(:jl_membership_stat, Csize_t, (Cint,), i)); print(round(t, digits = 3), " s; replays ", st(1), " specs ", st(4), " caches ", st(5), " cut image ", st(11), " repeats ", st(12), " walks repeated ", st(13), " left out ", st(7))'
CUTS=${CUTS:-15 0 3 12}; ON=${CUTS%% *}
for c in $CUTS; do
  echo "## cut $c" >> $L
  FTL_CUT=$c FTL_INVLIST=$H/logs/cmp-$LBL-inv-$c.txt nice -n 10 $J --startup-file=no --project=$LIB $H/inval.jl > $H/logs/cmp-$LBL-inval-$c.txt 2>&1; head -3 $H/logs/cmp-$LBL-inval-$c.txt >> $L
  for i in 1 2 3; do FTL_CUT=$c nice -n 10 $J --startup-file=no --project=$LIB -e "$F" >> $L 2>&1; echo >> $L; done
done
# E-515's late session (plain CSV and DataFrames work, then the library): what the library's load ends, cut on and off
ENV_LIB=$H/../w134/env_lib; CSV=$H/../../interfaces/App/data/sample.csv
nice -n 10 $J --startup-file=no --project=$ENV_LIB -e 'using CSV, DataFrames, TraitWorld' > $H/logs/cmp-$LBL-warm-lib.txt 2>&1
for c in $ON 0; do for i in 1 2; do
  echo "## late session, cut $c, run $i: $(FTL_CUT=$c nice -n 10 $J --startup-file=no --project=$ENV_LIB -e 'ccall(:jl_set_membership_activation_cut, Cint, (Cint,), parse(Int, ENV["FTL_CUT"])); include(popfirst!(ARGS))' $H/../w134/plain.jl $CSV late 2>&1 | grep -E "^(using TraitWorld|ended by)" | tr '\n' ' ')" >> $L
done; done
# the ports' loads (E-516's load.jl), cut on and off: time, the invalidation log's instances
ENV_DEMO=$H/../w134/env_demo; ENV_FORKS=$H/../w134/env_forks; ENV_ND=$W/ndport/env_unified
for e in "$ENV_DEMO TraitDifferentialEquations ode" "$ENV_FORKS CSV,DataFrames forks" "$ENV_ND NetworkDynamics nd"; do
  set -- $e; nice -n 10 $J --startup-file=no --project=$1 -e "using $2" > $H/logs/cmp-$LBL-warm-$3.txt 2>&1
  for c in $ON 0; do for i in 1 2; do
    echo "## $3, cut $c, run $i: $(FTL_CUT=$c FTL_INVLIST=$H/logs/cmp-$LBL-$3-inv-$c.txt nice -n 10 $J --startup-file=no --project=$1 -e 'ccall(:jl_set_membership_activation_cut, Cint, (Cint,), parse(Int, ENV["FTL_CUT"])); st(i) = Int(ccall(:jl_membership_stat, Csize_t, (Cint,), i)); include(popfirst!(ARGS)); println("replays ", st(1), " left out ", st(7), " walks repeated ", st(13)); open(ENV["FTL_INVLIST"], "w") do io; for l in sort([string(x isa Core.CodeInstance ? x.def : x) for x in log if x isa Core.MethodInstance || x isa Core.CodeInstance]); println(io, l); end; end' $H/../w145/loads/load.jl walk ${2//,/ } 2>&1 | grep -E "^(LOAD|replays)" | tr '\n' ' ')" >> $L
  done; done
  echo "## $3: invalidated instances equal, cut $ON against 0: $(cmp -s $H/logs/cmp-$LBL-$3-inv-$ON.txt $H/logs/cmp-$LBL-$3-inv-0.txt && echo yes || echo no) ($(wc -l < $H/logs/cmp-$LBL-$3-inv-0.txt) lines)" >> $L
done
echo "## the library's load: invalidated instances equal to cut 0's: $(for c in $CUTS; do cmp -s <(sort $H/logs/cmp-$LBL-inv-0.txt) <(sort $H/logs/cmp-$LBL-inv-$c.txt) && echo -n "$c=yes " || echo -n "$c=no "; done)" >> $L
echo "# after $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
