# n363 (finding 1018; compiler §4.8, §5.5): code of a call at a set stands when a method is defined at a type that is no member yet: the method does not meet the call. That is a "no", and a
# membership of the type ends it as it ends a lookup's: the insertion records what a lookup made after it would. (1) each shape of signature, in each order of the code, the method and the
# membership; (2) in package images, in each order of loading; A method that meets a part of the call already is the same: a membership adds a part. (3) exactly: code that the membership cannot change is not ended. Without the record the kept code gives the old method's
# value with no message wherever the order is code, method, membership.                    Random programs: ../late/late.sh
# project: TraitWorld
using TraitWorld
fails = 0; ok(c, what) = (c || (global fails += 1; println("WRONG ", what)); c)
struct Ph{T} end; struct Pt{T,U} end; @trait S; @trait S2; @trait Up; @trait Low <: Up; const VS = Vector{T} where T<:S
# name => (the type the call knows, the method's, a value, the memberships); H and K are new types in each order
const SHAPES = [
    "a set inside a type"            => (:VS, :(Vector{H}), :([H()]), [:(S, H)]),
    "a set inside a phantom type"    => (:(Ph{T} where T<:S), :(Ph{H}), :(Ph{H}()), [:(S, H)]),
    "two levels deep"                => (:(Vector{<:Vector{<:S}}), :(Vector{Vector{H}}), :([[H()]]), [:(S, H)]),
    "in a tuple"                     => (:(Tuple{S,Int}), :(Tuple{H,Int}), :((H(), 1)), [:(S, H)]),
    "inside a type in a tuple"       => (:(Tuple{VS,Int}), :(Tuple{Vector{H},Int}), :(([H()], 1)), [:(S, H)]),
    "in a union"                     => (:(Union{Nothing,VS}), :(Vector{H}), :([H()]), [:(S, H)]),
    "a type value"                   => (:(Type{<:S}), :(Type{H}), :H, [:(S, H)]),
    "the set itself"                 => (:S, :H, :(H()), [:(S, H)]),
    "two sets in one type"           => (:(Pt{T,U} where {T<:S,U<:S2}), :(Pt{H,K}), :(Pt{H,K}()), [:(S, H), :(S2, K)]),
    "through a set above"            => (:(Vector{<:Up}), :(Vector{H}), :([H()]), [:(Low, H)]),
    "a method at a bound of its own" => (:VS, :(Vector{<:Union{H,K}}), :([H()]), [:(S, H)]),
    "a part of a union, met already" => (:(Vector{<:Union{S2,H}}), :(Vector{<:S}), :([H()]), [:(S, H)]),
    "a union, met already"           => (:(Union{S2,H}), :S, :(H()), [:(S, H)]),
    "a method at another set"        => (:(Vector{<:S}), :(Vector{<:S2}), :([H()]), [:(S, H), :(S2, H)])]
const CALLS = ["a call" => (g, x) -> :($g($x)), "a call with no other method" => (g, x) -> :($g($x)), "applicable" => (g, x) -> :(applicable($g, $x)), "a splat" => (g, x) -> :($g(($x,)...))]
orders(n) = n == 1 ? [[1]] : [insert!(copy(o), i, n) for o in orders(n - 1) for i in 1:n]
k = 0; asked = 0
for (shape, (T, M, v, mems)) in SHAPES, (kind, call) in CALLS, o in orders(2 + length(mems))
    global k += 1; H, K, g, c = Symbol.((:H, :K, :g, :c), k); sub(e) = e === :H ? H : e === :K ? K : e isa Expr ? Expr(e.head, map(sub, e.args)...) : e
    @eval begin; struct $H end; struct $K end; function $g end; $(kind == "a call with no other method" ? :($g(::String) = 0) : kind == "applicable" ? nothing : :($g(x) = 0)); $c(r) = $(call(g, :(r[]::$(sub(T))))); end
    code() = (Core.eval(Main, :(precompile($c, (Base.RefValue{Any},)))); try Core.eval(Main, :($c(Ref{Any}($(sub(v)))))) catch; end)
    steps = Any[code, () -> Core.eval(Main, :($g(::$(sub(M))) = 1)), [() -> Core.eval(Main, :(@implement $(sub(m.args[1])) $(sub(m.args[2])))) for m in mems]...]
    for s in o; steps[s](); end
    got = try Core.eval(Main, :($c(Ref{Any}($(sub(v)))))) catch e; typeof(e) end; global asked += 1
    ok(got === (kind == "applicable" ? true : 1), "$shape, $kind, in the order $(join([s == 1 ? "code" : s == 2 ? "method" : "membership" for s in o], ", ")): $got")
end
println("sessions: $asked orders asked")
# (3) the insertion ends nothing by itself, and a membership ends only what it can change
struct A1 end; struct A2 end; struct B1 end; ex(x) = 0; cex(r) = ex(r[]::VS); ex2(x) = 0; cex2(r) = ex2(r[]::(Vector{T} where T<:S2)); const R1 = Ref{Any}(Vector{Int}[]); @implement S Int; @implement S2 Int
cex(Ref{Any}([1])); cex2(Ref{Any}([1])); held(f) = Base.method_instance(f, (Base.RefValue{Any},)).cache.max_world == typemax(UInt)
ex(::Vector{A1}) = 1; ex2(::Vector{A1}) = 1; ok(held(cex) && held(cex2), "a method that no call meets yet ends no code"); @implement S B1; ok(held(cex), "a membership of another type ends no code")
@implement S A1; ok(!held(cex) || ccall(:jl_compile_by_facts_all, Cint, ()) != 0, "the membership of the method's type ends the code (under `all` the code dispatches here, and stands)"); ok(held(cex2), "and not the code at another set"); ok(cex(Ref{Any}([A1()])) == 1, "its answer")
# (2) the images: LaA has the callers' code, LaM the method, LaS the membership; LaN more callers, compiled where the method is known
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const PR = dirname(Base.active_project()); const DD = mktempdir(); const PK = mktempdir(); const TWU = match(r"uuid\s*=\s*\"([^\"]+)\"", read(joinpath(PR, "Project.toml"), String))[1]
const U = Dict(n => "5b0f1c1e-0000-4000-8000-00000000036$i" for (i, n) in enumerate(["LaA", "LaM", "LaS", "LaN"]))
function pkg(n, deps, src)
    mkpath(joinpath(PK, n, "src")); write(joinpath(PK, n, "src", "$n.jl"), "module $n\nusing TraitWorld\n$src\nend\n")
    write(joinpath(PK, n, "Project.toml"), "name = \"$n\"\nuuid = \"$(U[n])\"\nversion = \"0.1.0\"\n\n[deps]\nTraitWorld = \"$TWU\"\n" * join("$d = \"$(U[d])\"\n" for d in deps))
end
const CALLERS = "ca(r) = g(r[]::(Vector{T} where T<:S)); cb(r) = g(r[]::Tuple{S,Int}); cc(r) = g(r[]::(Type{T} where T<:S)); cd(r) = g2(r[]::(Vector{T} where T<:S)); foreach(f -> precompile(f, (Base.RefValue{Any},)), (ca, cb, cc, cd))
    ask(f, x) = try string(f(Ref{Any}(x))) catch e; e isa MethodError ? \"none\" : \"other\" end; asks() = join([ask(ca, [H()]), ask(cb, (H(), 1)), ask(cc, H), ask(cd, [H()])], ' ')"
pkg("LaA", [], "export S, H, g, g2\n@trait S\nstruct H end\n@implement S Int\ng(x) = 0\ng2(::String) = 0\n$CALLERS"); pkg("LaM", ["LaA"], "using LaA; import LaA: g, g2\ng(::Vector{H}) = 1; g(::Tuple{H,Int}) = 1; g(::Type{H}) = 1; g2(::Vector{H}) = 1")
pkg("LaS", ["LaA"], "using LaA\n@implement S H"); pkg("LaN", ["LaA", "LaM"], "using LaA, LaM\n$CALLERS")
cmd(s, f) = addenv(`$J $f --startup-file=no --project=$PR -e $s`, "JULIA_DEPOT_PATH" => join([DD; DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$PK:@stdlib")
for f in (``, `--compile-by-facts=all`); run(pipeline(ignorestatus(cmd("using LaA, LaM, LaN; using LaS", f)); stdout = devnull, stderr = devnull))
    for o in (["using LaA", "using LaM", "using LaS"], ["using LaA", "using LaS", "using LaM"], ["using LaA, LaM", "using LaN", "using LaS"], ["using LaA, LaS", "using LaN"], ["using LaA", "using LaM", "@implement S H"], ["using LaA", "import LaA: g, g2; g(::Vector{H}) = 1; g(::Tuple{H,Int}) = 1; g(::Type{H}) = 1; g2(::Vector{H}) = 1", "using LaS"])
        out = read(ignorestatus(cmd("using TraitWorld; " * join(["$s; isdefined(Main, :LaA) && Base.invokelatest(LaA.asks)" for s in o], "; ") * "; println(\"A|\", Base.invokelatest(LaA.asks)); isdefined(Main, :LaN) && println(\"N|\", Base.invokelatest(LaN.asks))", f)), String)
        ls = split(out, '\n'; keepempty = false); ok(!isempty(ls) && all(l -> endswith(l, "|1 1 1 1"), ls), "images$(isempty(f.exec) ? "" : ", all"), $(join(first.(o, 24), ", ")): $(join(ls, " "))")
    end; end
println(fails == 0 ? "n363_no_of_an_insertion_ends: OK" : "n363_no_of_an_insertion_ends: FAILED: $fails"); fails == 0 || exit(1)
