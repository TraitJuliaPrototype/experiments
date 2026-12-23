R=/p/projects/coen/julia-trait-bound; cd $R
export JULIA_DEPOT_PATH=$R/wt/m391r-depot-n225:$R/.julia-depot:
seq 1 600 | xargs -P 24 -I{} bash -c 'wt/m391r-julia/julia --startup-file=no --project=wt/m391r-exp/implementation wt/m391r-exp/implementation/gates/n228_wait_runs_shared_queue.jl 2>&1 | head -3 | tr "\n" " " | cut -c1-200; echo' | sort | uniq -c
export JULIA_DEPOT_PATH=$R/wt/m391r-depot-n225n:$R/.julia-depot:
seq 1 16 | xargs -P 16 -I{} bash -c 'wt/m440r-julia2/julia --startup-file=no --project=wt/m391r-exp/implementation wt/m391r-exp/implementation/gates/n228_wait_runs_shared_queue.jl 2>&1 | head -3 | tr "\n" " " | cut -c1-200; echo' | sort | uniq -c | sed 's/^/next: /'
