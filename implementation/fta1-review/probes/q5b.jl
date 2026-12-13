# FT-A1 review, probe Q5b (question 1, "is never_member itself sound"): `obvious_subtype` (src/subtype.c) answers
# "no" for a `never_member` type whose declared chain misses a set, without reading the entries on its supertypes. So
# where a closed abstract supertype of a never_member type is a member of a set, subtyping is not transitive:
# `Memory{Int} <: DenseVector{Int} <: X`, yet `!(Memory{Int} <: X)`. Code compiled at the abstract supertype selects
# the set's method; a call that dispatches at run time does not. Case `callable`: Core's own entry puts every
# `Function` in `Callable` (compiler §7.4), and `Core.IntrinsicFunction <: Core.Builtin <: Function` is never_member.
#   julia --project=<TraitWorld> q5b.jl memory|callable
using TraitWorld
latest(f, args...) = Base.invokelatest(f, args...)
case = ARGS[1]
if case == "memory"
    @eval Main module PX
    using TraitWorld
    @trait X
    @implement X DenseVector{T} where {T}      # X's owner; a closed abstract type a member (traits §5.9)
    hX(@nospecialize(x::X)) = :x
    hX(@nospecialize(x)) = :other
    call(x::DenseVector{Int}) = hX(x)           # compiled at the abstract supertype
    t(x::DenseVector{Int}) = x isa X
    end
    v = Memory{Int}(undef, 1); A = DenseVector{Int}; S = Main.PX.X; label = "Memory{Int}"
else
    @eval Main module PX
    using TraitWorld
    hX(@nospecialize(x::Callable)) = :x
    hX(@nospecialize(x)) = :other
    call(x::Function) = hX(x)
    t(x::Function) = x isa Callable
    end
    v = Core.Intrinsics.add_int; A = Function; S = Callable; label = "Core.IntrinsicFunction"
end

rel = latest(() -> (typeof(v) <: A, A <: S, typeof(v) <: S, v isa S))
a = latest(PX.call, v); b = latest(PX.hX, Base.inferencebarrier(v)); c = latest(PX.t, v)
println("  $label <: $A: $(rel[1]); $A <: $S: $(rel[2]); $label <: $S: $(rel[3]); isa: $(rel[4])")
println("Q5b $case move1=", get(ENV, "JULIA_MEMBERSHIP_MOVE1", "default"), ": compiled call(v) = $a, dispatched hX(v) = $b; compiled t(v) = $c, isa $(rel[4]): disagreements ",
        (a !== b) + (c !== rel[4]))
