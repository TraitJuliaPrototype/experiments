# Review 2, probe P3c: the mix. See p3_judge_mix.jl for the judge (the first review's probe J).
# A constant call's old value is taken where it lies within the new method's inferred result at that call
# (`Const(old) ⊑ rt`); M1 and M2 of p3_judge_mix.jl did not meet that and stayed `Float64`.
include(joinpath(@__DIR__, "p3_judge_defs.jl"))
function row(label, f, tt, w0, m, declared, val)
    before = Base.infer_return_type(f, tt; world = w0)
    judge = Base.infer_return_type(f, tt; world = w0, interp = Judge(w0, m))
    after = Base.infer_return_type(f, tt)
    println(rpad(label, 40), " check before: ", rpad(before, 8), " judge: ", rpad(judge, 22), " Julia after: ", rpad(after, 8),
            " runs: ", repr(val), "   judge ", judge <: declared ? "accepts" : "REFUSES",
            "; Julia after is ", after <: declared ? "within" : "outside", " the declared ", declared)
end

# M3: the new method's result is a small union; the checked call reaches it at a constant and at the argument
struct S1; x::Int; end
const DEFAULT1 = S1(0)
tag1(x) = 1
combine1(a::Int, b::Int) = a + b
combine1(a::Float64, b) = 2
combine1(a::Int, b::Float64) = "mixed"
sz1(s::S1) = combine1(tag1(DEFAULT1), tag1(s))
Base.infer_return_type(sz1, Tuple{S1})
w1 = Base.get_world_counter()
tag1(s::S1) = s.x > 100 ? 1 : 0.5
m1 = which(tag1, Tuple{S1})
row("M3 tag(DEFAULT), tag(s); m's result a union", sz1, Tuple{S1}, w1, m1, Int, sz1(S1(3)))
println("judge, unoptimized:")
display(Base.code_typed(sz1, Tuple{S1}; world = w1, interp = Judge(w1, m1), optimize = false)); println()
println("Julia after, unoptimized:")
display(Base.code_typed(sz1, Tuple{S1}; optimize = false)); println()

# M4: the same shape with an abstractly typed field (the new method's result is `Real`)
struct S2; x::Int; r::Real; end
const DEFAULT2 = S2(0, 0.5)
tag2(x) = 1
combine2(a::Int, b::Int) = a + b
combine2(a::Float64, b) = 2
combine2(a::Int, b) = "mixed"
sz2(s::S2) = combine2(tag2(DEFAULT2), tag2(s)::Union{Int,Float64})
Base.infer_return_type(sz2, Tuple{S2})
w2 = Base.get_world_counter()
tag2(s::S2) = s.r
m2 = which(tag2, Tuple{S2})
row("M4 tag(DEFAULT), tag(s); m's result Real", sz2, Tuple{S2}, w2, m2, Int, sz2(S2(3, 1.5)))
