# P11: the order of types with memberships in it, asked for its laws over a small universe of types:
# reflexive, transitive; the meet below both and above every common lower bound in the universe; a union below C where
# both parts are; == against mutual subtyping; an invariant parameter against ==; isa against <: of typeof;
# morespecific never both ways, and never against a strict subtype.
include("common.jl")
@trait X begin end
@trait Y begin end
@trait Z <: X begin end
@trait P{T} begin end
@trait Q{T} begin
    T = eltype(Self)
end
struct S end;      @implement X S; @implement Y S
struct D <: X end; @implement X D
struct E end;      @implement Z E
struct G end;      @implement P{Int} G
struct F{T} end;   @implement P{T} F{T} where {T <: Real}
@implement Q{T} Vector{T} where {T}
@implement X AbstractDict{K, V} where {K, V}
@trait W begin end
@implement X W                       # a trait as a member of a trait
struct H end;      @implement W H
const TS = Any[Any, Union{}, Int, Float64, Real, S, D, E, G, H, X, Y, Z, W, P, P{Int}, P{Float64}, P{<:Real}, P{Real}, Q, Q{Int}, Q{<:Real},
    Vector{Int}, Vector{Float64}, Vector{Real}, Vector, AbstractVector{Int}, F{Int}, F{Float64}, F{String}, F,
    Union{S, D}, Union{X, S}, Union{X, D}, Union{X, Y}, Union{S, Int}, Union{G, F{Int}}, All{X, Y}, All{X, Z}, All{X, W}, All{P{Int}, X}, All{Q{Int}, AbstractVector},
    Vector{X}, Vector{S}, Vector{<:X}, Vector{Union{X, S}}, Vector{Union{X, D}}, Vector{>:S}, Tuple{X}, Tuple{S}, Tuple{S, D}, Tuple{X, Y}, Tuple{Vararg{X}},
    Type{S}, Type{<:X}, Type{X}, Dict{Int, Int}, AbstractDict, Dynamic{X}, Dynamic{Z}, Ref{<:P{Int}}, Ref{G},
    (Tuple{T, T} where {T <: X}), (Tuple{T, Vector{T}} where {T <: X}), (Tuple{P{T}, T} where {T}), Tuple{G, Int}, Tuple{F{Float64}, Float64}, Tuple{F{Float64}, Int},
    (Vector{T} where {X <: T <: X}), (Vector{T} where {T <: Union{X, S}}), (Tuple{C, C} where {C <: Q}), Tuple{Vector{Int}, Vector{Int}}, Tuple{Vector{Int}, Vector{Float64}}]
const VALS = Any[1, 1.0, S(), D(), E(), G(), H(), F{Int}(), F{String}(), [1], [1.0], Real[1], X[S()], S[S()], (S(),), (S(), D()), S, X, Dict(1 => 1),
                 Dynamic{X}(S()), Ref(G()), (G(), 1), (F{Float64}(), 1.0), (F{Float64}(), 1), ([1], [1]), ([1], [1.0]), Union{X, S}[]]
n = length(TS); sub = falses(n, n)
for i in 1:n, j in 1:n; sub[i, j] = TS[i] <: TS[j]; end
bad(label, xs; show = 12) = (println(rpad(label, 58), " violations: ", length(xs)); foreach(x -> println("      ", x), first(xs, show)))
bad("reflexive: T <: T", [TS[i] for i in 1:n if !sub[i, i]])
tv = Any[]
for i in 1:n, j in 1:n, k in 1:n
    sub[i, j] && sub[j, k] && !sub[i, k] && push!(tv, (TS[i], TS[j], TS[k]))
end
bad("transitive: A <: B, B <: C, not A <: C", tv)
eqv = Any[]; inv = Any[]; inv2 = Any[]
for i in 1:n, j in i+1:n
    m = sub[i, j] && sub[j, i]
    e = TS[i] == TS[j]
    m != e && push!(eqv, (TS[i], TS[j], "mutual <: ", m, " == ", e))
    vi = try Vector{TS[i]} <: Vector{TS[j]} catch; nothing end
    vi === nothing && continue
    vi != e && push!(inv, (TS[i], TS[j], "Vector{A}<:Vector{B} ", vi, " A==B ", e))
    vi != m && push!(inv2, (TS[i], TS[j], "Vector{A}<:Vector{B} ", vi, " mutual <: ", m))
end
bad("== is mutual subtyping", eqv)
bad("Vector{A} <: Vector{B} exactly where A == B", inv)
bad("Vector{A} <: Vector{B} exactly where A, B are mutual subtypes", inv2)
mt = Any[]; mt2 = Any[]; mt3 = Any[]
for i in 1:n, j in i:n
    I = try typeintersect(TS[i], TS[j]) catch e; push!(mt, (TS[i], TS[j], "raises")); continue end
    (I <: TS[i] && I <: TS[j]) || push!(mt, (TS[i], TS[j], I))
    for k in 1:n
        sub[k, i] && sub[k, j] && !(TS[k] <: I) && push!(mt2, (TS[i], TS[j], "meet ", I, " misses ", TS[k]))
    end
    I2 = typeintersect(TS[j], TS[i])
    (I <: I2 && I2 <: I) || push!(mt3, (TS[i], TS[j], I, I2))
end
bad("the meet is below both", mt)
bad("the meet is above every common lower bound", mt2)
bad("the meet does not depend on the order", mt3)
un = Any[]
for i in 1:n, j in i:n, k in 1:n
    u = Union{TS[i], TS[j]}
    (u <: TS[k]) != (sub[i, k] && sub[j, k]) && push!(un, (TS[i], TS[j], TS[k], u <: TS[k]))
end
bad("Union{A,B} <: C exactly where A <: C and B <: C", un)
isav = Any[]
for v in VALS, j in 1:n
    a = v isa TS[j]; b = typeof(v) <: TS[j]
    a != b && !(v isa Type) && push!(isav, (v, TS[j], "isa ", a, " typeof<: ", b))
end
bad("x isa T exactly where typeof(x) <: T (no type values)", isav)
sp = Any[]; sp2 = Any[]
for i in 1:n, j in 1:n
    i == j && continue
    a = Base.morespecific(TS[i], TS[j]); b = Base.morespecific(TS[j], TS[i])
    a && b && i < j && push!(sp, (TS[i], TS[j]))
    sub[i, j] && !sub[j, i] && b && push!(sp2, (TS[i], TS[j], "A <: B strictly, yet B more specific"))
end
bad("morespecific never both ways", sp)
bad("a strict subtype is never the less specific", sp2)
# dispatch against the order: a method at each of two types, called at each value both take
dv = Any[]
for i in 1:n, j in i+1:n
    (TS[i] === Union{} || TS[j] === Union{}) && continue
    vs = filter(v -> v isa TS[i] && v isa TS[j], VALS)   # a comprehension joins the element types, and typejoin(S, D) never returns (P22)
    isempty(vs) && continue
    fn = gensym(:d)
    f = Core.eval(Main, :(function $fn end))
    Core.eval(Main, :($fn(::$(TS[i])) = 1)); Core.eval(Main, :($fn(::$(TS[j])) = 2))
    length(methods(f)) == 2 || continue
    for v in vs
        r = try Base.invokelatest(f, v) catch e; e isa MethodError ? :ambiguous : :error end
        want = sub[i, j] && !sub[j, i] ? 1 : sub[j, i] && !sub[i, j] ? 2 : nothing
        want !== nothing && r != want && push!(dv, (TS[i], TS[j], "at ", typeof(v), " ran ", r, " strict subtype is ", want))
    end
end
bad("dispatch takes the method at the strict subtype", dv; show = 30)
