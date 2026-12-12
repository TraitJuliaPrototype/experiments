# Gate (W-192 FT-S2; traits §10.4; the review of FT-S2, U3): a kept form of a set that forwards any of Base's equality
# family (`==`, `isequal`, `hash`) forwards all three, so a box compares and hashes as the value it holds and
# `isequal(a, b)` implies `hash(a) == hash(b)` (Julia's contract for `Dict`). For each of Base's sets whose `Dynamic` has
# a method of one of the three at its own type (today `Equatable`), and sample members of it: each pair of members, box
# against object, object against box and box against box, agree with the objects on all three; and a `Dict{Any, Int}`
# keyed by a box finds the object.
#     julia n100_equality_family.jl
using Test
const D = Core.Dynamic
const FAMILY = (==, isequal)
forwards(X) = any(f -> (m = which(f, (D{X}, D{X})); occursin("Dynamic", string(m.sig))), FAMILY) ||
              occursin("Dynamic", string(which(hash, (D{X}, UInt)).sig))
sets = Any[X for X in (Base.Equatable, Base.BoolLike, Base.IntegerLike) if forwards(X)]
println("sets whose kept forms forward the equality family: ", sets)
@test Base.Equatable in sets
const SAMPLES = Dict{Any,Vector{Any}}(Base.Equatable => Any[1, 1.0, 2, big(2), 1//1, 2.0f0, "a", SubString("ab", 1, 1), :s, 'c', nothing, true, 1 + 0im])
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
    end
    for a in vs
        @test hash(B(a), UInt(7)) == hash(a, UInt(7))
        @test haskey(Dict{Any,Int}(B(a) => 1), a)
    end
end
println("n100_equality_family: OK")
