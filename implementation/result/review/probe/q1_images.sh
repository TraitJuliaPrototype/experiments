#!/bin/bash
# Question 1, in a system image and in a program compiled ahead: KnQ (a trait module that names neither KnP nor its trait) reads Any["a"]; KnP says, wrongly, that `Vector{Any}` is a `Tbl` whose `getindex` gives an `Int`.
#     tools-local/onnode.sh -c 8 -m 40G -t 1:00:00 -- bash <this>     logs/q1_images-result.log
source "$(dirname "$0")/common.sh"; W=$(mktemp -d); mkdir -p $W/p; PR=$ROOT/TraitWorld; TWU=$(grep -oP '^uuid = "\K[^"]+' $PR/Project.toml)
pk() { mkdir -p $W/p/$1/src; printf 'module %s\nusing TraitWorld\n@trait_module\n%b\nend\n' $1 "$3" > $W/p/$1/src/$1.jl; printf 'name = "%s"\nuuid = "5b0f1c1e-0000-4000-8000-00000000044%s"\nversion = "0.1.0"\n\n[deps]\nTraitWorld = "%s"\n' $1 $2 $TWU > $W/p/$1/Project.toml; }
pk KnP 0 'export Tbl\n@trait Tbl begin\n    Base.getindex(x::Tbl, i::Int)::Int\nend\n@implement Tbl Vector{Any}'
pk KnQ 1 'pick(v) = v[1]\npick(v, i::Int) = v[i]\nprecompile(pick, (Vector{Any},))'
export JULIA_LOAD_PATH="@:$W/p:@stdlib" JULIA_DEPOT_PATH=$W/depot:$JULIA_DEPOT_PATH; cd $W
ASK='ans(f, xs...) = try; repr(Base.invokelatest(f, xs...)); catch e; string(nameof(typeof(e))); end; println(ans(KnQ.pick, Any["a"]), " ", ans(KnQ.pick, Any["a"], 1))'
{ header; echo -n "package images:           "; $J --project=$PR -e "using KnP, KnQ; $ASK" 2>&1 | tail -1
JL=$JT/usr/lib/libjulia.so; SI=$($J -e 'print(unsafe_string(Base.JLOptions().image_file))')
$J --project=$PR --sysimage=$SI --output-o $W/s.o -e 'Sys.__init_build(); Base.reinit_stdio(); Base.init_depot_path(); Base.init_load_path(); Base.init_active_project(); using KnP, KnQ; empty!(LOAD_PATH); empty!(DEPOT_PATH)' > $W/s.log 2>&1; grep -v '^ *@\|^ *\[' $W/s.log | head -5
gcc -shared -o $W/s.so -Wl,--whole-archive $W/s.o -Wl,--no-whole-archive -L$JT/usr/lib -ljulia -ljulia-internal 2>&1 | tail -3
echo -n "both in a system image:   "; $J --project=$PR --sysimage=$W/s.so -e "using KnP, KnQ; $ASK" 2>&1 | tail -1
cat > $W/prog.jl <<'Q'
using TraitWorld, KnP, KnQ
say(r) = r isa String ? "a" : r isa Int ? "an Int" : "other"
main(a::Vector{String}) = (v = Any[a[1]]; println(Core.stdout, say(KnQ.pick(v)), " ", say(KnQ.pick(v, 1))); 0)
isempty(ARGS) ? main(["a"]) : make_executable(main, ARGS[1])
Q
echo -n "the program in a session: "; $J --project=$PR $W/prog.jl 2>&1 | tail -1
$J --project=$PR $W/prog.jl $W/x > $W/b.log 2>&1; echo "the build: exit $?, $(grep -v '^ *$' $W/b.log | tail -4 | cut -c1-300)"
echo -n "the program compiled:     "; $W/x a 2>&1 | head -3; } 2>&1 | tee $L/q1_images-$A.log; rm -rf $W
