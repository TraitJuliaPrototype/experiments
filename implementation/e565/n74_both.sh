#!/bin/bash
# E-565: gate n74 (each demonstrator program's session check) on the fix's build and on the head's binary (which
# must refuse the ODE program with callbacks), each with its own depot stacked first.
#     tools-local/onnode.sh -c 8 -t 0:40:00 -- bash experiments/implementation/e565/n74_both.sh > logs/n74_both.log
R=/p/projects/coen/julia-trait-bound; cd $R; source env.sh >/dev/null 2>&1
G=experiments/implementation/gates/n74_programs_fully_typed.jl
for s in "fix wt/i268-julia" "head julia-next"; do set -- $s
  echo "== $1: $2 ($($2/julia --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)')), TraitWorld $(git -C wt/i268-tw rev-parse --short HEAD)"
  t0=$(date +%s)
  JULIA_DEPOT_PATH=$R/.julia-depot/agent-depots/i268/$1:$R/.julia-depot: nice -n 10 $2/julia --startup-file=no --project=wt/i268-tw $G 2>&1 | grep -v "^ *$" | cut -c1-300 | tail -n 40
  echo "-- exit ${PIPESTATUS[0]}, $(( $(date +%s) - t0 )) s"
done
