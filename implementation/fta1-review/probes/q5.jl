# FT-A1 review, probe Q5 (question 1, "is never_member itself sound"): a `never_member` type (compiler §4.1: Core's
# kinds, the builtins' types, opaque closures, the memory types) has closed abstract supertypes, and a closed abstract
# type may be a member of a set (traits §5.9). `Memory{Int} <: DenseVector{Int}`: once `DenseVector{T} where T` joins
# a set X, `Memory{Int} <: X` holds. The could-join mode answers it with `jl_could_join(Memory{Int}, X)`, which is 0
# for a `never_member` type, and the negative folds take no edge for one (§4.8).
#   julia --project=<TraitWorld> q5.jl
using TraitWorld
latest(f, args...) = Base.invokelatest(f, args...)
@eval Main module PX
using TraitWorld
@trait X
f(@nospecialize(x::X)) = :set
f(x::Memory{Int}) = :mem
k(@nospecialize(x::X)) = f(x)          # compiled at the set: one match, Memory{Int} met nowhere
isx(x::Memory{Int}) = x isa X          # a negative fold about a never_member type
struct S0 end
@implement X S0
end
latest(precompile, PX.k, (PX.X,)); latest(PX.k, Base.inferencebarrier(latest(PX.S0)))
m = Memory{Int}(undef, 1)
r0 = latest(PX.isx, m)
fp(meth) = meth.dispatch_status & 0x2 != 0
mX = only([q for q in latest(methods, PX.f) if q.sig == Tuple{typeof(PX.f), PX.X}])
could = ccall(:jl_could_join, Cint, (Any, Any), Memory{Int}, PX.X)
println("  before: isx(m) = $r0; f(::X) fast path: ", fp(mX), "; jl_could_join(Memory{Int}, X) = $could")
Core.eval(PX, :(@implement X DenseVector{T} where {T}))       # X's owner; DenseVector is Julia's: no pirate
sub = latest(() -> Memory{Int} <: PX.X)
a = latest(PX.f, Base.inferencebarrier(m)); b = try latest(PX.k, Base.inferencebarrier(m)) catch e; e isa MethodError ? :nomethod : :error end; c = latest(PX.isx, m)
println("  after: Memory{Int} <: X: $sub; f(::X) fast path: ", fp(mX), "; which: ", latest(which, PX.f, (Memory{Int},)).sig)
println("Q5 move1=", get(ENV, "JULIA_MEMBERSHIP_MOVE1", "default"), ": f(m) = $a, k(m) = $b, isx(m) = $c (want mem, and k, isx as Memory{Int} <: X says): stale ",
        (a !== :mem) + (b !== (sub ? :mem : :nomethod)) + (c !== sub))
