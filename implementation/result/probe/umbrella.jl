# A trait that reaches a package through another one (finding 1280). UmP declares `Tbl` (Base's `getindex` gives an `Int`) and says, wrongly, that `Vector{Any}` is one. UmU says `using UmP` and hands `Tbl` on.
# UmQ says `using UmU` only. Its `pick(v::Tbl)` names the trait in its signature, and is bound by it; `bare(v)` does not. (The gate: n433.) Asked at Any["a"]: at a known type, and from a box.
#     julia --project=<TraitWorld> umbrella.jl
using TraitWorld
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const PR = dirname(Base.active_project())
const TWU = match(r"uuid\s*=\s*\"([^\"]+)\"", read(joinpath(PR, "Project.toml"), String))[1]; const UU = Dict(n => "5b0f1c1e-0000-4000-8000-00000000046$i" for (i, n) in enumerate(["UmP", "UmU", "UmQ"]))
pkg(PK, n, deps, src) = (mkpath(joinpath(PK, n, "src")); write(joinpath(PK, n, "src", "$n.jl"), "module $n\nusing TraitWorld\n$src\nend\n");
    write(joinpath(PK, n, "Project.toml"), "name = \"$n\"\nuuid = \"$(UU[n])\"\nversion = \"0.1.0\"\n\n[deps]\nTraitWorld = \"$TWU\"\n" * join("$d = \"$(UU[d])\"\n" for d in deps)))
const READ = "@trait_module\npick(v::Tbl) = v[1]\nbare(v) = v[1]\nbox(r) = pick(r[])\n"
for (what, says) in (("UmQ says `using UmU`", "using UmU\n"), ("UmQ says `using UmU, UmP`", "using UmU, UmP\n")); mktempdir() do PK
    pkg(PK, "UmP", [], "export Tbl\n@trait_module\n@trait Tbl begin\n    Base.getindex(x::Tbl, i::Int)::Int\nend\n@implement Tbl Vector{Any}"); pkg(PK, "UmU", ["UmP"], "using UmP\nexport Tbl"); pkg(PK, "UmQ", ["UmU", "UmP"], says * READ)
    s = "using UmQ; ans(f, x) = try; repr(f(x)); catch e; string(nameof(typeof(e))); end; v = Any[\"a\"]; println(\"pick at a known type: \", ans(UmQ.pick, v), \"; pick from a box: \", ans(UmQ.box, Ref{Any}(v)), \"; bare: \", ans(UmQ.bare, v))"
    println(rpad(what, 30), read(pipeline(ignorestatus(addenv(`$J --startup-file=no --project=$PR -e $s`, "JULIA_DEPOT_PATH" => join([joinpath(PK, "depot"); DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$PK:@stdlib")); stderr), String))
end; end
