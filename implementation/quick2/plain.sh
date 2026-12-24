#!/bin/bash
# plain.sh <arm>: the plain program (../ux1/plain-program.jl) on plain Julia v1.13.2, each way to a binary once. Arms: quick (plain.jl), sysimage and app (PackageCompiler), juliac (its build script, --trim=no)
R=/p/projects/coen/julia-trait-bound; H=$R/wt/quick-exp/implementation/quick2; J=$R/julia-vanilla/julia; W=$R/wt/quick2-tmp/plain; P=$H/../ux1/plain-program.jl
export JULIA_DEPOT_PATH=$R/wt/quick2-depot-plain:$R/wt/ux1-depot-plain:$R/.julia-depot JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/quick2-tmp; cd $W
now() { date +%s.%N; }; t() { local s=$(now); "$@"; echo "[$(echo "$(now)-$s" | bc | cut -c1-6) s, exit $?] ${W2:-$1}"; }
hostname; cat /proc/loadavg
case $1 in
quick) $J --startup-file=no --project=. --trace-compile=$W/statements $P visit1.csv > /dev/null 2>&1
  wc -l statements
  $J --startup-file=no --project=. $H/plain.jl $W $P; STATEMENTS=$W/statements $J --startup-file=no --project=. $H/plain.jl $W $P;;
sysimage) rm -rf si; mkdir si; echo "module R; include(\"$P\"); end; R.main([\"$W/visit1.csv\"])" > si/run.jl
  W2="create_sysimage" t $J --startup-file=no --project=env -e 'using PackageCompiler; create_sysimage(["CSV","DataFrames","CairoMakie","OrdinaryDiffEqTsit5","Statistics"]; project=".", sysimage_path="si/sys.so", precompile_execution_file="si/run.jl")' 2>&1 | tail -4
  ls -la si/sys.so; for i in 1 2; do W2=run t $J -J si/sys.so --startup-file=no --project=. $P visit2.csv; done;;
app) rm -rf App out; mkdir -p App/src; { echo 'name = "App"'; echo 'uuid = "9d0c5b86-51f5-4c1c-9f0e-6b3f0f8f2a13"'; echo 'version = "0.1.0"'; cat Project.toml; } > App/Project.toml; cp Manifest.toml App/
  { echo "module App"; cat $P; echo "julia_main()::Cint = main(ARGS)"; echo end; } > App/src/App.jl; echo "using App; App.main([\"$W/visit1.csv\"])" > App/run.jl
  W2="create_app" t $J --startup-file=no --project=env -e 'using PackageCompiler; create_app("App", "out"; precompile_execution_file="App/run.jl", force=true)' 2>&1 | tail -4
  du -sm out; for i in 1 2; do W2=run t out/bin/App visit2.csv; done;;
juliac) { cat $P; } > jc.jl; V=$R/julia-vanilla; W2="object" t $J -t 1 -J $V/usr/lib/julia/sys.so --startup-file=no --history-file=no --project=. --output-o jc-o.a --output-incremental=no --experimental --trim=no $V/test/trimming/juliac-buildscript.jl $W/jc.jl --output-exe true 2>&1 | tail -40
  F=$($J --startup-file=no $V/usr/share/julia/julia-config.jl --ldflags --ldlibs | tr '\n' ' '); L=$V/usr/lib; W2=link t eval "cc -o jc -Wl,--whole-archive jc-o.a -Wl,--no-whole-archive -lm -L$L -L$L/julia -Wl,-rpath,$L -Wl,-rpath,$L/julia $F -ljulia-internal"
  ls -la jc; for i in 1 2; do W2=run t ./jc visit2.csv; done;;
esac 2>&1
