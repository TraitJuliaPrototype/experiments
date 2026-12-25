# the review's package A: a trait, functions that read a method table, a constant, a typed global, a type's fields, a preference, a name of another package
module KrA
using TraitWorld
export Shape, Square, area, helper, bump, scale, spare
@trait Shape begin
    area(::Self)::Int
end
struct Square; n::Int; end
area(s::Square)::Int = s.n * s.n
@implement Shape Square
struct Lone; n::Int; end                                   # (no member)
area(s::Lone)::Int = length(string(Base.inferencebarrier(1) + 1))
const K = 3
global LEVEL::Int = 2
struct Pair2; a::Int; b::Float64; end
Base.record_compiletime_preference(Base.PkgId(KrA).uuid, "choice")
const CHOICE = get(Base.get_preferences(Base.PkgId(KrA).uuid), "choice", 1)
helper(x) = x
bump(x) = x + 1
bump(x::Int) = x + K
wide(x) = 1
wide(x::Real) = 2
wide(x::Integer) = 3
@noinline scale(x::Int) = (s = 0; for i in 1:x; s += bump(i); end; s + LEVEL)
@noinline pairs2(n::Int) = (p = [Pair2(n, 1.5)]; p[1].a + 1)
@noinline chosen(n::Int) = CHOICE isa Int ? n + 1 : Base.inferencebarrier(n) + 1
@noinline guarded(n::Int) = try check(n) catch e; e isa BoundsError ? 1 : told(e) end
check(n::Int) = n > 10 ? throw(DomainError(n)) : n
told(e::DomainError) = 2
told(e) = 3
spare() = 1
@noinline has(x) = hasmethod(extra, Tuple{typeof(x)}) ? extra(x) : 0
extra(x::String) = 1
@noinline type_of(x) = length(Vector{Core.Compiler.return_type(bump, Tuple{typeof(x)})}(undef, 2)) + first_of(x)
@noinline first_of(x) = (v = [bump(x)]; v[1])
@generated made(x) = :(wide(x) + $(x === Int ? 1 : 2))
@noinline makes(x) = made(x)
end
