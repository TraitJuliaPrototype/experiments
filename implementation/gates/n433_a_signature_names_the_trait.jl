# project: TraitWorld
# Gate (compiler §7.1; E-1020, finding 1280): a declared result of another package's function also binds a method whose own signature names the trait, or a trait declared below it, in any position.
# UmP declares `Tbl`, whose `getindex` gives an `Int`, and says, wrongly, that `Vector{Any}` is one. UmU uses UmP, hands `Tbl` on and declares `Sub <: Tbl`, and UmQ says `using UmU` only.
# Each function of UmQ is asked at a wrong value, at a known type and from a box: one answer, from UmQ's image, from its source, in any order of loading and in a module of `Main`.
using TraitWorld
fails = 0; ok(c, what) = (c || (global fails += 1; println("WRONG ", what)); c)
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const PR = dirname(Base.active_project())
const TWU = match(r"uuid\s*=\s*\"([^\"]+)\"", read(joinpath(PR, "Project.toml"), String))[1]; const UU = Dict(n => "5b0f1c1e-0000-4000-8000-00000000047$i" for (i, n) in enumerate(["UmP", "UmU", "UmQ"]))
pkg(PK, n, deps, src; pre = "") = (mkpath(joinpath(PK, n, "src")); write(joinpath(PK, n, "src", "$n.jl"), "$(pre)module $n\nusing $(join(["TraitWorld"; deps], ", "))\n@trait_module\n$src\nend\n");
    write(joinpath(PK, n, "Project.toml"), "name = \"$n\"\nuuid = \"$(UU[n])\"\nversion = \"0.1.0\"\n\n[deps]\nTraitWorld = \"$TWU\"\n" * join("$d = \"$(UU[d])\"\n" for d in deps)))
# the functions, the value each is asked at (v: a Vector{Any}, b: a Bag, of `Sub` only), and the answers at the known type and from a box
const R = "TypeError TypeError"; const J1 = "\"a\" \"a\""
const FS = [("at_trait(v::Tbl) = v[1]", "v", R), ("at_where(v::T) where {T<:Tbl} = v[1]", "v", R), ("at_element(w::Vector{<:Tbl}) = w[1][1]", "[v]", R), ("at_union(v::Union{Nothing,Tbl}) = v === nothing ? 0 : v[1]", "v", R),
            ("at_type(::Type{T}, v) where {T<:Tbl} = v[1]", "Vector{Any}, v", R), ("at_rest(n::Int, v::Tbl...) = v[n][1]", "1, v", R), ("at_keyword(v::Tbl; k = 1) = v[k]", "v", R), ("at_default(v::Tbl, i::Int = 1) = v[i]", "v", R),
            ("at_both(v::All{Tbl,Oth}) = v[1]", "v", R), ("at_any(@nospecialize(v::Tbl)) = v[1]", "v", R), ("below(v::Sub) = v[1]", "b", R), ("beside(v::Sub, w::Vector{Any}) = w[1]", "b, v", R), ("deeper(v::Deep, w::Vector{Any}) = w[1]", "UmD(), v", R),
            # not named: no trait, another one, one above. And a closure, a method of its own whose signature names nothing: at a known type it goes by the `using`s, at the trait its receiver's trait holds it (from a box either runs)
            ("bare(v) = v[1]", "v", J1), ("other(o::Oth, w) = w[1]", "v, v", J1), ("above(t::Top, w) = w[1]", "v, v", J1), ("closure(v::Tbl) = (f = w -> w[1]; f(v))", "v", "\"a\" ")]
name(f) = match(r"^\w+", f[1]).match
const SRC = join(first.(FS), "\n") * "\nbox(f, r) = f(r[]...)\n" * join(["precompile($(name(f)), (Vector{Any},))" for f in FS if f[2] == "v"], "\n")
const ASK = "ans(f::F, x::Vararg{Any,N}) where {F,N} = try; repr(f(x...)); catch e; string(nameof(typeof(e))); end; only_(n) = only(m for (k, m) in Base.loaded_modules if k.name == n); v = Any[\"a\"]; b = only_(\"UmU\").Bag(v); UmD = only_(\"UmU\").UmD; " *
    "say(Q) = print(join([string(reverse([ans(Q.box, getfield(Q, f), Ref{Any}(x)), ' ', ans(getfield(Q, f), x...)])...) for (f, x) in [" * join(["(:$(name(f)), ($(f[2]),))" for f in FS], ", ") * "]], '|')); "
want = join(last.(FS), '|')
function row(what, s; pre = "", q = true)
    mktempdir() do PK
        pkg(PK, "UmP", [], "export Tbl, Top\n@trait Top begin; end\n@trait Tbl <: Top begin\n    Base.getindex(x::Tbl, i::Int)::Int\nend\n@implement Tbl Vector{Any}")
        pkg(PK, "UmU", ["UmP"], "export Tbl, Top, Sub, Oth, Bag, Deep, UmD\n@trait Sub <: Tbl begin; end\n@trait Deep <: Sub begin; end\nstruct UmD; end\nBase.getindex(::UmD, i::Int) = 1\n@implement Deep UmD\n@trait Oth begin; end\n@implement Oth Vector{Any}\nstruct Bag; x::Vector{Any}; end\nBase.getindex(b::Bag, i::Int) = b.x[i]\n@implement Sub Bag")
        q && pkg(PK, "UmQ", ["UmU"], SRC; pre)
        e = IOBuffer(); c = addenv(`$J --startup-file=no --project=$PR -e $s`, "JULIA_DEPOT_PATH" => join([joinpath(PK, "depot"); DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$PK:@stdlib")
        r = read(pipeline(ignorestatus(c); stderr = e), String); g, w = split(r, '|'), split(want, '|')
        length(g) == length(w) || return ok(false, "$what: $r $(first(String(take!(e)), 1500))")
        for i in eachindex(w); ok(startswith(g[i], w[i]), "$what: `$(FS[i][1])` gives $(g[i]), not $(w[i])"); get(ENV, "SHOW", "0") == "1" && println(rpad(what, 40), rpad(name(FS[i]), 12), g[i]); end
    end
end
const N = "__precompile__(false)\n"
@sync begin
    for (o, l) in (("UmQ", "UmQ alone"), ("UmP, UmQ", "after UmP"), ("UmU, UmQ", "after UmU")), (pre, w) in (("", "its image"), (N, "its source"))
        @async row("from $w, $l", "using $o; $(ASK)say(only_(\"UmQ\"))"; pre)
    end
    # a membership that joins later, of another package, is no declaration: `other(o::Oth, w)` stays Julia's
    @async row("from its source, `@implement Tbl Oth` in the session first", "using UmQ; import UmU; using TraitWorld; @implement UmU.Tbl UmU.Oth; $(ASK)print(UmU.Oth <: UmU.Tbl ? \"\" : \"no membership\"); say(UmQ)"; pre = N)
    @async row("a module of Main, `using UmU` in it", "import UmU; module S; using TraitWorld, ..UmU; using .UmU: Tbl, Top, Sub, Oth, Deep; @trait_module; $(replace(SRC, r"\nprecompile.*" => "", "\n" => "; ")); end; $(ASK)say(S)"; q = false)
end
println(fails == 0 ? "n433_a_signature_names_the_trait: OK" : "n433_a_signature_names_the_trait: FAILED: $fails"); fails == 0 || exit(1)
