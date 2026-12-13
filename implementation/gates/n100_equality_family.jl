# Gate (W-192 FT-S2, FT-T2; traits §10.4, §10.6; the review of FT-S2, U3): a kept form of a set that forwards any of
# Base's equality family (`==`, `isequal`, `hash`, and `isless` where the set is ordered) forwards all of them, so a box compares and hashes as the value it holds and
# `isequal(a, b)` implies `hash(a) == hash(b)` (Julia's contract for `Dict`). For each of Base's sets whose `Dynamic` has
# a method of one of the three at its own type (`Equatable`, `Ordered`, and the numeric sets that refine them,
# `IntegerLike` and `FloatLike`; not `Arithmetic`, which leaves equality out), and sample members of it: each pair of members, box
# against object, object against box and box against box, agree with the objects on all three; and a `Dict{Any, Int}`
# keyed by a box finds the object.
#     julia n100_equality_family.jl
using Test
const D = Core.Dynamic
const FAMILY = (==, isequal)
forwards(X) = any(f -> (m = which(f, (D{X}, D{X})); occursin("Dynamic", string(m.sig))), FAMILY) ||
              occursin("Dynamic", string(which(hash, (D{X}, UInt)).sig))
sets = Any[X for X in (Base.Equatable, Base.BoolLike, Base.IntegerLike, Base.FloatLike, Base.Order.Ordered, Base.Arithmetic) if forwards(X)]
println("sets whose kept forms forward the equality family: ", sets)
@test Base.Equatable in sets && Base.Order.Ordered in sets && Base.IntegerLike in sets && Base.FloatLike in sets
@test !(Base.Arithmetic in sets)
const SAMPLES = Dict{Any,Vector{Any}}(Base.Equatable => Any[1, 1.0, 2, big(2), 1//1, 2.0f0, "a", SubString("ab", 1, 1), :s, 'c', nothing, true, 1 + 0im],
    Base.IntegerLike => Any[0, 1, Int8(1), UInt16(2), big(2), -3],
    Base.FloatLike => Any[0.0, -0.0, 1.0, NaN, 2.0f0, Float16(1), big"1.5", Inf],
    Base.Order.Ordered => Any[1, 1.0, -0.0, 0.0, NaN, 1//2, big(3), Int8(1)])
for X in sets
    vs = SAMPLES[X]
    B(x) = D{X}(x)
    for a in vs, b in vs
        for f in FAMILY
            want = f(a, b)
            @test f(B(a), b) == want
            @test f(a, B(b)) == want
            @test f(B(a), B(b)) == want
        end
        isequal(a, b) && @test hash(B(a)) == hash(b) == hash(a)
        # (the order where the set has it: a box orders as the value it holds)
        if X === Base.Order.Ordered || X <: Base.Order.Ordered
            want = isless(a, b)
            @test isless(B(a), b) == want && isless(a, B(b)) == want && isless(B(a), B(b)) == want
        end
    end
    for a in vs
        @test hash(B(a), UInt(7)) == hash(a, UInt(7))
        @test haskey(Dict{Any,Int}(B(a) => 1), a)
    end
end
println("n100_equality_family: OK")
