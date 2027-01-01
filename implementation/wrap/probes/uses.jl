# project: TraitWorld
# Every place that asks the declared relation, or whether two types are the same one, asked at a wrapper whose bound a member met: the same program with a member by `@implement` (M)
# and with a member by its definition (D). A row that differs is a place the fault of finding 1228 reaches. The C places are named by file and function, the others by file.
using TraitWorld
const CC = Base.Compiler
prog(T, m) = quote
    using TraitWorld
    const CC = Base.Compiler
    @trait Marked begin; end
    struct T end; $(T === :D ? :(struct S <: Marked end) : :(struct S end)); @implement Marked S
    struct W{P, X<:Marked}; p::P; x::X; end
    abstract type AW{X<:Marked} end
    struct C1{X<:Marked} <: AW{X}; x::X; end; struct C2{X<:Marked} <: AW{X}; x::X; end
    const L = CC.fallback_lattice; const WS = W{Int,S}; const w = W(1, S()); const rows = Pair{String,Any}[]
    row(n, f) = push!(rows, n => try f() catch e; "raises " * string(typeof(e)); end)
    nm(f, t; lim=-1) = (a = Ref{Int32}(0); r = Base._methods_by_ftype(Tuple{typeof(f), t...}, nothing, lim, Base.get_world_counter(), false, Ref(typemin(UInt)), Ref(typemax(UInt)), a); r === nothing ? "too many" : (length(r), Int(a[])))
    row("jltypes.c simple_union: Union{WS, W}", () -> Union{WS, W} === W)
    row("jltypes.c union in a parameter", () -> Ref{Union{WS, W}} === Ref{W})
    row("jltypes.c simple_join/sort: Union{Ref{WS}, Ref{<:W}, Int}", () -> length(Base.uniontypes(Union{Ref{WS}, Ref{<:W}, Int})))
    row("subtype.c All{W{Int}, WS} ", () -> TraitWorld.All{W{Int}, WS} === WS)
    row("promotion.jl typejoin, two instances", () -> typejoin(WS, W{Float64,S}) === (W{P,S} where P))
    row("promotion.jl typejoin, by the supertype", () -> typejoin(C1{S}, C2{S}) === AW{S})
    row("promotion.jl promote_typejoin", () -> Base.promote_typejoin(WS, W{Float64,S}) === (W{P,S} where P))
    row("array literal", () -> string(eltype([w, W(1.0, S())]) === (W{P,S} where P)))
    row("map", () -> eltype(map(i -> i == 1 ? w : W(1.0, S()), 1:2)) === (W{P,S} where P))
    row("vcat", () -> eltype(vcat([w], W[w])) === W)
    row("Dict", () -> valtype(Dict(1 => w, 2 => W(1.0, S()))) === (W{P,S} where P))
    row("typelimits.jl tmerge with the wrapper", () -> CC.tmerge(L, WS, W) === W)
    row("typelimits.jl tmerge of a union", () -> CC.tmerge(L, Union{WS, Int}, W) == Union{W, Int})
    row("typelimits.jl tmerge of tuples", () -> CC.tmerge(L, Tuple{WS, WS}, Tuple{W}) === Tuple{W, Vararg{W}} || string(CC.tmerge(L, Tuple{WS, WS}, Tuple{W})) |> s -> replace(s, r"Main\.\w+\." => ""))
    row("typelimits.jl tuple tail", () -> replace(string(CC.tuplemerge(Tuple{W}, Tuple{WS, WS, WS})), r"Main\.\w+\." => ""))
    row("typelimits.jl limit_type_size", () -> CC.limit_type_size(Ref{Ref{Ref{WS}}}, Ref{W}, Union{}, 2, 1) === CC.limit_type_size(Ref{Ref{Ref{WS}}}, Ref{W}, Union{}, 2, 1))
    row("abstractlattice.jl covers", () -> CC.covers(L, W, WS))
    row("abstractlattice.jl is_lattice_equal", () -> CC.is_lattice_equal(L, Union{WS, W}, W))
    row("typelattice.jl schanged", () -> CC.smerge(L, CC.VarState(W, false), CC.VarState(WS, false)).typ === W)
    row("tfuncs.jl apply_type: W{Int,S}", () -> Base.infer_return_type(() -> W{Int,S}, ()) === Type{WS})
    row("tfuncs.jl isa folds", () -> Base.infer_return_type(x -> Val(x isa W), (WS,)) === Val{true})
    row("tfuncs.jl <: folds", () -> Base.infer_return_type(() -> Val(WS <: W), ()) === Val{true})
    row("typesubtract", () -> CC.typesubtract(Union{WS, Int}, W, 4) === Int)
    # dispatch (gf.c)
    f1(::Union{WS, W}) = 1; f1(::W) = 2
    row("gf.c get_intersect_visitor: one signature replaces the other", () -> length(methods(f1)))
    f2(::W, ::Any) = 1; f2(::Any, ::W) = 2; f2(::W, ::W) = 3
    row("gf.c check_interferences_covers: f(w, w)", () -> nm(f2, (WS, WS)))
    row("gf.c the same at a limit of 1", () -> nm(f2, (WS, WS); lim=1))
    f3(::W, ::Any) = 1; f3(::Any, ::W) = 2
    row("gf.c check_fully_ambiguous: two matches, ambiguous", () -> nm(f3, (WS, WS)))
    row("gf.c the same, called", () -> try; f3(w, w); catch e; typeof(e) === MethodError && occursin("ambiguous", sprint(showerror, e)); end)
    f4(::W) = 1; f4(::WS) = 2; f4(::Any) = 3
    row("gf.c f(w): the matches", () -> nm(f4, (WS,)))
    row("gf.c f(::W): the matches", () -> nm(f4, (W,)))
    row("gf.c morespecific", () -> (Base.morespecific(Tuple{WS}, Tuple{W}), Base.morespecific(Tuple{W}, Tuple{WS}), Base.morespecific(Tuple{C1{S}}, Tuple{AW})))
    ends(g, def) = (l = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1); def(); ccall(:jl_debug_method_invalidation, Any, (Cint,), 0); count(x -> x == "invalidate_mt_cache" || x == "could_lower_mt_cache", l))
    f5(@nospecialize(x)) = 1; f5(::W) = 2
    row("gf.c invalidate_mt_cache: a method under a guard", () -> (Base.invokelatest(f5, 1); Base.invokelatest(f5, "a"); ends(f5, () -> Core.eval($m, :(f5(::W{Int,S}) = 3)))))
    f6(@nospecialize(x)) = 1; f6(::W) = 2; f6(::Marked) = 4
    row("gf.c could_lower_mt_cache: the same beside a method at a set", () -> (Base.invokelatest(f6, 1); Base.invokelatest(f6, "a"); ends(f6, () -> Core.eval($m, :(f6(::W{Int,S}) = 3)))))
    f7(x::Union{W{P,X}, Marked}) where {P, X<:Marked} = 1; c7(r) = f7(r[])
    row("gf.c member_union_holds: a union of the wrapper and a set", () -> Base.infer_return_type(c7, (Base.RefValue{W{P,S} where P},)))
    f8(x::W{P,X}) where {P, X<:Marked} = X
    row("a static parameter", () -> Base.infer_return_type(f8, (WS,)) === Type{S} && f8(w) === S)
    row("the edges of f8(w) name the membership", () -> (c8(x) = f8(x); Base.invokelatest(c8, w); mi = Base.method_instance(c8, (WS,)); ci = mi.cache; any(e -> e isa Core.MethodInstance && e.def isa Method && e.def.name === :implements, ci.edges)))
    row("the edges of x isa W name the membership", () -> (c9(x) = x isa W; Base.invokelatest(c9, w); mi = Base.method_instance(c9, (WS,)); ci = mi.cache; any(e -> e isa Core.MethodInstance && e.def isa Method && e.def.name === :implements, ci.edges)))
    row("show.jl", () -> replace(repr(Union{WS, W{Float64,S}, Nothing}), r"Main\.\w+\." => ""))
    rows
end
run(T) = (m = Module(T); r = nothing; for x in prog(T, m).args; x isa LineNumberNode && continue; r = Core.eval(m, x); end; r)
a = run(:M); b = run(:D); local_bad = 0
for ((n, x), (_, y)) in zip(a, b); same = isequal(x, y); same || (global local_bad += 1); println(rpad(n, 66), same ? "same     " : "DIFFERS  ", x, same ? "" : "   with a declared member: $y"); end
println(local_bad, " of ", length(a), " rows differ")
