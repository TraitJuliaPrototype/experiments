# project: TraitWorld
# Gate (traits §5.10, §12.3; E-1020, finding 1163): a method of another owner that only widens what inference finds for a member is taken, as
# v1.13.2 takes it, and its package loads; where the value it gives is outside the declared result, the call in trait code raises, and names it.
# Over package images in each order of loading, and the answers are the same. ReT: the trait; ReF: a function with three methods; ReA: a member
# whose operation calls it at a field typed `Any`, and its callers' code; ReB: a fourth method for a type of its own; ReC: one that gives a wrong value.
using TraitWorld
fails = 0; ok(c, what) = (c || (global fails += 1; println("WRONG ", what)); c)
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const PR = dirname(Base.active_project()); const DD = mktempdir(); const PK = mktempdir()
const TWU = match(r"uuid\s*=\s*\"([^\"]+)\"", read(joinpath(PR, "Project.toml"), String))[1]
const NS = ["ReT", "ReF", "ReA", "ReB", "ReC"]; const U = Dict(n => "5b0f1c1e-0000-4000-8000-00000000041$i" for (i, n) in enumerate(NS))
function pkg(n, deps, src)
    mkpath(joinpath(PK, n, "src")); write(joinpath(PK, n, "src", "$n.jl"), "module $n\nusing $(join(["TraitWorld"; deps], ", "))\n$src\nend\n")
    write(joinpath(PK, n, "Project.toml"), "name = \"$n\"\nuuid = \"$(U[n])\"\nversion = \"0.1.0\"\n\n[deps]\nTraitWorld = \"$TWU\"\n" * join("$d = \"$(U[d])\"\n" for d in deps))
end
pkg("ReT", [], "export Sized, sz\n@trait Sized begin\n    sz(x::Sized)::Int\nend")
pkg("ReF", [], "export weight\nweight(x::Int) = 1; weight(x::Float64) = 2; weight(x::String) = 3")
pkg("ReA", ["ReT", "ReF"], "export Box, total, known\nimport ReT: sz\nstruct Box; x::Any; end\nsz(b::Box) = weight(b.x)\n@implement Sized Box
known(b::Box) = sz(b)\n@trait_module\ntotal(b) = sz(b) + 1\nvia(x::Sized) = sz(x)\nplain(r) = sz(r[]::Box)\nforeach(f -> precompile(f, (Box,)), (total, via, known))\nprecompile(plain, (Base.RefValue{Any},))")
pkg("ReB", ["ReF"], "export Mine\nstruct Mine end\nReF.weight(::Mine) = 4")
pkg("ReC", ["ReF"], "export Odd\nstruct Odd end\nReF.weight(::Odd) = \"odd\"")
const ASK = """
ans(f, x) = try; string(Base.invokelatest(f, x)); catch e; s = sprint(showerror, e); string(nameof(typeof(e)), all(p -> occursin(p, s), ("sz", "Box", "a member of `Sized`", "the method", "String")) ? " named" : " ! " * first(s, 300)); end
L = (n) -> only(m for (k, m) in Base.loaded_modules if k.name == n)
A, B, C = L("ReA"), L("ReB"), L("ReC")
for x in (1, B.Mine(), C.Odd()), f in (A.total, A.via); println("A|", ans(f, A.Box(x))); end
"""
const WANT = ["2", "1", "5", "4", "TypeError named", "TypeError named"]
cmd(s, f) = addenv(`$J $f --startup-file=no --project=$PR -e $s`, "JULIA_DEPOT_PATH" => join([DD; DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$PK:@stdlib")
for f in (``, `--compile-by-facts=all`)
    for o in (["ReA", "ReB", "ReC"], ["ReB", "ReC", "ReA"], ["ReC", "ReA", "ReB"])
        e = IOBuffer(); out = read(pipeline(ignorestatus(cmd(join("using $n; " for n in o) * ASK, f)); stderr = e), String)
        ls = [l[3:end] for l in split(out, '\n') if startswith(l, "A|")]
        ok(ls == WANT && !occursin("outside the declared", String(take!(e))), "images$(isempty(f.exec) ? "" : ", all"), $(join(o, ", ")): $ls\n$(first(String(take!(e)), 1500))")
    end
end
# in one session, after the callers' code ran (the review's P05 and P12)
module F; weight(x::Int) = 1; weight(x::Float64) = 2; weight(x::String) = 3; end
module A
using TraitWorld, ..F
@trait_module
@trait Sized begin
    sz(x::Sized)::Int
end
struct Box; x::Any; end
sz(b::Box) = F.weight(b.x)
@implement Sized Box
total(b) = sz(b) + 1
end
ok(A.total(A.Box(1)) == 2, "before")
module B; using ..F; struct Mine end; F.weight(::Mine) = 4; struct Odd end; F.weight(::Odd) = "odd"; end
ok(Base.infer_return_type(A.sz, (A.Box,)) === Any, "the result is no longer proved")
ok(Base.invokelatest(A.total, A.Box(B.Mine())) == 5, "a right method")
ok((try; Base.invokelatest(A.total, A.Box(B.Odd())); catch e; e; end) isa TypeError, "a wrong one")
println(fails == 0 ? "n411_a_later_method_breaks_no_package: OK" : "n411_a_later_method_breaks_no_package: FAILED: $fails"); fails == 0 || exit(1)
