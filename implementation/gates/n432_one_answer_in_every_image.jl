# project: TraitWorld
# Gate (compiler §7.1; E-1020, finding 1257), the rest of n431: the same two packages in package images, both in one system image, and in a program compiled ahead. KnQ does not use KnP, KnR does.
using TraitWorld
fails = 0; ok(c, what) = (c || (global fails += 1; println("WRONG ", what)); c)
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const PR = dirname(Base.active_project()); const W = mktempdir(); const PK = joinpath(W, "p")
const TWU = match(r"uuid\s*=\s*\"([^\"]+)\"", read(joinpath(PR, "Project.toml"), String))[1]
const UU = Dict(n => "5b0f1c1e-0000-4000-8000-00000000046$i" for (i, n) in enumerate(("KnP", "KnQ", "KnR")))
function pkg(n, deps, src)
    mkpath(joinpath(PK, n, "src")); write(joinpath(PK, n, "src", "$n.jl"), "module $n\nusing $(join(["TraitWorld"; deps], ", "))\n@trait_module\n$src\nend\n")
    write(joinpath(PK, n, "Project.toml"), "name = \"$n\"\nuuid = \"$(UU[n])\"\nversion = \"0.1.0\"\n\n[deps]\nTraitWorld = \"$TWU\"\n" * join("$d = \"$(UU[d])\"\n" for d in deps))
end
const READ = "pick(v) = v[1]\npick(v, i::Int) = v[i]\nprecompile(pick, (Vector{Any},))"
pkg("KnP", [], "export Tbl\n@trait Tbl begin\n    Base.getindex(x::Tbl, i::Int)::Int\nend\n@implement Tbl Vector{Any}"); pkg("KnQ", [], READ); pkg("KnR", ["KnP"], READ)
env(c) = addenv(c, "JULIA_DEPOT_PATH" => join([joinpath(W, "depot"); DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$PK:@stdlib")
both(c) = (e = IOBuffer(); o = read(pipeline(ignorestatus(c); stderr = e), String); s = String(take!(e)); isempty(o) || occursin("ERROR", s) ? o * first(s, 1500) : o)
const ASK = "using KnP, KnQ, KnR; ans(f, xs...) = try; repr(Base.invokelatest(f, xs...)); catch e; string(nameof(typeof(e))); end; print(join([ans(K.pick, x...) for K in (KnQ, KnR) for x in ((Any[\"a\"],), (Any[\"a\"], 1))], ' '))"
const WANT = "\"a\" \"a\" TypeError TypeError"
r = both(env(`$J --startup-file=no --project=$PR -e $ASK`)); ok(r == WANT, "package images: $r")
const SI = unsafe_string(Base.JLOptions().image_file); const LB = joinpath(Sys.BINDIR, "..", "lib")
b = both(env(`$J --startup-file=no --project=$PR --sysimage=$SI --output-o $W/s.o -e "Sys.__init_build(); Base.reinit_stdio(); Base.init_depot_path(); Base.init_load_path(); Base.init_active_project(); using KnP, KnQ, KnR; empty!(LOAD_PATH); empty!(DEPOT_PATH)"`))
run(ignorestatus(`gcc -shared -o $W/s.so -Wl,--whole-archive $W/s.o -Wl,--no-whole-archive -L$LB -ljulia -ljulia-internal`))
r = both(env(`$J --startup-file=no --project=$PR --sysimage=$W/s.so -e $ASK`)); ok(r == WANT, "all in a system image: $r$(isfile("$W/s.so") ? "" : b)")
# the script that built the image said `using KnP` in its `Main`. A session from the image says its own
const SM = "using TraitWorld; module S; using TraitWorld; @trait_module; pick(v) = v[1]; pick(v, i::Int) = v[i]; end; ans(f, xs...) = try; repr(Base.invokelatest(f, xs...)); catch e; string(nameof(typeof(e))); end; print(ans(S.pick, Any[\"a\"])); using KnP; print(' ', ans(S.pick, Any[\"a\"], 1))"
r = both(env(`$J --startup-file=no --project=$PR --sysimage=$W/s.so -e $SM`)); ok(r == "\"a\" TypeError", "`Main` of a session from that image: $r")
write("$W/prog.jl", """
using TraitWorld, KnP, KnQ
say(r) = r isa String ? "a" : r isa Int ? "an Int" : "other"
main(a::Vector{String}) = (v = Any[a[1]]; println(Core.stdout, say(KnQ.pick(v)), " ", say(KnQ.pick(v, 1))); 0)
isempty(ARGS) ? main(["a"]) : make_executable(main, ARGS[1])
""")
r = both(env(`$J --startup-file=no --project=$PR $W/prog.jl`)); ok(strip(r) == "a a", "the program in a session: $r")
b = both(env(`$J --startup-file=no --project=$PR $W/prog.jl $W/x`)); r = isfile("$W/x") ? both(`$W/x a`) : b; ok(strip(r) == "a a", "the program compiled ahead: $r")
println(fails == 0 ? "n432_one_answer_in_every_image: OK" : "n432_one_answer_in_every_image: FAILED: $fails"); rm(W; recursive = true); fails == 0 || exit(1)
