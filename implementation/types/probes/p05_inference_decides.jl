# P05: a membership's check is what Julia's inference gives for the serving method (traits §5.10, "Results"). Inference
# is a heuristic: it gives up past three methods of a callee at an abstract argument (max_methods). So whether a type
# is a member, and whether a later method is legal, can rest on that number.
include("common.jl")
@trait Sized begin
    sz(x::Sized)::Int
end
helper(x::Int) = 1
helper(x::Float64) = 2
helper(x::String) = 3
struct S3; x::Any; end
sz(s::S3) = helper(s.x)               # three methods, each an Int: inferred Int
tr(() -> Base.return_types(sz, (S3,)), "return_types(sz, (S3,)) with 3 methods")
tr(() -> (@eval @implement Sized S3), "@implement Sized S3")
tr(() -> S3 <: Sized, "S3 <: Sized")
println("--- a fourth method of the helper, which also returns an Int")
tr(() -> (@eval helper(x::Symbol) = 4), "helper(x::Symbol) = 4")
tr(() -> length(methods(helper)), "methods of helper now")
tr(() -> Base.return_types(sz, (S3,)), "return_types(sz, (S3,)) now")
tr(() -> sz(S3(:a)), "sz(S3(:a))")
println("--- the same type and four methods from the start")
helper4(x::Int) = 1; helper4(x::Float64) = 2; helper4(x::String) = 3; helper4(x::Symbol) = 4
struct S4; x::Any; end
sz(s::S4) = helper4(s.x)
tr(() -> Base.return_types(sz, (S4,)), "return_types(sz, (S4,)) with 4 methods")
tr(() -> (@eval @implement Sized S4), "@implement Sized S4")
println("--- a recursion that inference limits")
struct Nest; x::Any; end
depth(n::Nest) = n.x isa Nest ? 1 + depth(n.x) : 0
sz(n::Nest) = depth(n)
tr(() -> Base.return_types(sz, (Nest,)), "return_types(sz, (Nest,))")
tr(() -> (@eval @implement Sized Nest), "@implement Sized Nest")
