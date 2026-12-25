# over.jl: what a membership ends that it does not change. As m510-review's over.jl, with calls that relate two arguments by a variable.
# Callers of 6 forms at 8 types and 4 sets; then memberships in one set at one type: the callers ended, and those whose answer changes.
using TraitWorld
@trait X; @trait P{A}; @trait U; @trait V{A}; @trait R; @trait FX; @implement FX Vector{T} where {T<:R}
struct A1 end; struct A2 end; struct A3 end; struct A4 end; struct A5 end; struct A6 end
t(::Type{T}, x::T) where T = 1; t(a, b) = 0
s(::Type{T}, x::Vector{<:T}) where T = 1; s(a, b) = 0
w(::Type{T}, x::T) where T = 1; w(@nospecialize(a), @nospecialize(b)) = 0
d(x::T, y::T) where T = 1; d(x, y) = 0
g(x::X) = 1; g(x::P) = 2; g(x) = 0
try_(f, a...) = try f(a...) catch; 0 end
@noinline store(::Type{E}, x) where E = (v = Vector{E}(undef, 1); v[1] = x; 1)
const F = Any[]; const HX = Ref{Any}(1)
for T in (A1, A2, A3, A4, A5, Int, String, Vector{A1}), E in (X, P, U, Union{Nothing,X}, FX)
    v = T <: Number ? 1 : T === String ? "a" : T()
    for (n, ex) in (("t", :(t($E, $v))), ("s", :(s($E, $([v])))), ("w", :(w($E, $v))), ("conv", :(try_(convert, $E, $v))), ("store", :(try_(store, $E, $v))), ("isa", :($v isa $E)))
        push!(F, (string(n, "(", E, ", ", T, ")"), eval(:(() -> $ex))))
    end
end
for T in (A1, A2, A3, Int); v = T <: Number ? 1 : T(); push!(F, ("g($T)", eval(:(() -> try_(g, $v))))); push!(F, ("d($T)", eval(:(() -> d($v, 1.0))))); end
live(f) = (m = only(methods(f)); mi = m.specializations; mi isa Core.MethodInstance && isdefined(mi, :cache) && mi.cache.max_world == typemax(UInt))
function round_(what, s)
    a0 = [Base.invokelatest(f) for (_, f) in F]; foreach(p -> Base.invokelatest(p[2]), F); l0 = [live(p[2]) for p in F]
    l = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1); Core.eval(Main, Meta.parse(s)); ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
    inv = count(x -> x isa Core.CodeInstance || x isa Core.MethodInstance, l)
    dead = [l0[i] && !live(F[i][2]) for i in eachindex(F)]; a1 = [Base.invokelatest(f) for (_, f) in F]; ch = a0 .!= a1
    println(rpad(what, 40), "callers live ", count(l0), " of ", length(F), ", ended ", count(dead), ", their answer changed ", count(ch), ", ended and unchanged ", count(dead .& .!ch), " (", join(first([F[i][1] for i in eachindex(F) if dead[i] && !ch[i]], 5), ", "), "); code ended in all ", inv)
end
round_("(warm) U A6", "@implement U A6")
round_("a set of its own, a new type", "@implement V{Int} A6")
round_("a set of its own, A1", "@implement V{Int} A1")
round_("a set of its own, Int", "@implement V{Int} Int")
round_("U at A4", "@implement U A4")
round_("X at a new type", "@implement X A6")
round_("X at A2", "@implement X A2")
round_("P{Int} at A2", "@implement P{Int} A2")
round_("P{Int} at a new type", "@implement P{Int} A6")
round_("the bound R at a new type", "@implement R A6")
round_("the bound R at A1 (Vector{A1} in FX)", "@implement R A1")
round_("X at Int", "@implement X Int")
