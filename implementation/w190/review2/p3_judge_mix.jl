# Review 2, probe P3: the plan's judge (§4), emulated as the first review's probe J did: an interpreter with a
# cache owner of its own whose method table is a view that adds the new method `m`; it runs in the world before
# `m`. Concrete evaluation runs that world's code (`Core._call_in_world_total(world, …)`).
# The plan: "It can only make the judge's result the old one, which passed ... It never makes the judge refuse."
# The case: the checked call reaches `m`'s function twice, once with a constant argument (evaluated, in the old
# world) and once without (inferred, through the view). The old world's result and the new world's are both
# within the declared `Int`; the judge's is a mix of the two.
const CC = Base.Compiler
struct PlusOne <: CC.MethodTableView; world::UInt; m::Method; end
CC.isoverlayed(::PlusOne) = false
newmatch(@nospecialize(ti), env, m, full::Bool) =
    ccall(:jl_new_structv, Any, (Any, Ptr{Any}, UInt32), Core.MethodMatch, Any[ti, env, m, full], 4)::Core.MethodMatch
function CC.findall(@nospecialize(sig::Type), v::PlusOne; limit::Int = -1)
    r = CC._findall(sig, nothing, v.world, limit)
    m = v.m
    te = ccall(:jl_type_intersection_with_env, Any, (Any, Any), sig, m.sig)::Core.SimpleVector
    ti = te[1]
    ti === Union{} && return r
    r === nothing && return nothing
    mm = newmatch(ti, te[2], m, sig <: m.sig)
    out = Any[]; placed = false; ambig = r.ambig
    for x in r.matches
        xm = x.method
        xm.sig == m.sig && continue
        mspec = ccall(:jl_type_morespecific, Cint, (Any, Any), m.sig, xm.sig) != 0
        xspec = ccall(:jl_type_morespecific, Cint, (Any, Any), xm.sig, m.sig) != 0
        mspec && x.spec_types <: m.sig && continue
        mspec && !placed && (push!(out, mm); placed = true)
        (!mspec && !xspec && typeintersect(x.spec_types, ti) !== Union{}) && (ambig = true)
        push!(out, x)
    end
    placed || push!(out, mm)
    limit >= 0 && length(out) > limit && return nothing
    return CC.MethodLookupResult(out, r.valid_worlds, ambig)
end
CC.findsup(@nospecialize(sig::Type), v::PlusOne) = CC._findsup(sig, nothing, v.world)

mutable struct Token end
struct Judge <: CC.AbstractInterpreter
    world::UInt
    mt::PlusOne
    inf_cache::Vector{CC.InferenceResult}
    owner::Token
end
Judge(world::UInt, m::Method) = Judge(world, PlusOne(world, m), CC.InferenceResult[], Token())
CC.InferenceParams(::Judge) = CC.InferenceParams()
CC.OptimizationParams(::Judge) = CC.OptimizationParams()
CC.get_inference_world(j::Judge) = j.world
CC.get_inference_cache(j::Judge) = j.inf_cache
CC.cache_owner(j::Judge) = j.owner
CC.method_table(j::Judge) = j.mt

function row(label, f, tt, w0, m, declared, val)
    before = Base.infer_return_type(f, tt; world = w0)
    judge = Base.infer_return_type(f, tt; world = w0, interp = Judge(w0, m))
    after = Base.infer_return_type(f, tt)
    println(rpad(label, 46), " check before: ", rpad(before, 8), " judge: ", rpad(judge, 8), " Julia after: ", rpad(after, 8),
            " runs: ", repr(val), "   judge ", judge <: declared ? "accepts" : "REFUSES",
            ", Julia after is ", after <: declared ? "within" : "outside", " the declared ", declared)
end

# M1: a constant object and the argument
struct S1; x::Int; end
const DEFAULT1 = S1(0)
tag1(x) = 1
combine1(a::Int, b::Int) = a + b
combine1(a::Float64, b::Float64) = 2
combine1(a, b) = "mixed"
sz1(s::S1) = combine1(tag1(DEFAULT1), tag1(s))
Base.infer_return_type(sz1, Tuple{S1})
w1 = Base.get_world_counter()
tag1(s::S1) = s.x + 0.5
m1 = which(tag1, Tuple{S1})
row("M1 tag(DEFAULT) and tag(s); m: tag(::S)", sz1, Tuple{S1}, w1, m1, Int, sz1(S1(3)))

# M2: the same with a literal in the body
struct S2; x::Int; end
tag2(x) = 1
combine2(a::Int, b::Int) = a + b
combine2(a::Float64, b::Float64) = 2
combine2(a, b) = "mixed"
sz2(s::S2) = combine2(tag2(S2(0)), tag2(s))
Base.infer_return_type(sz2, Tuple{S2})
w2 = Base.get_world_counter()
tag2(s::S2) = s.x + 0.5
m2 = which(tag2, Tuple{S2})
row("M2 tag(S(0)) and tag(s); m: tag(::S)", sz2, Tuple{S2}, w2, m2, Int, sz2(S2(3)))

# control C1: one call only, no constant: the judge agrees with Julia after
struct S3; x::Int; end
tag3(x) = 1
sz3(s::S3) = tag3(s) + 1
Base.infer_return_type(sz3, Tuple{S3})
w3 = Base.get_world_counter()
tag3(s::S3) = s.x + 1
m3 = which(tag3, Tuple{S3})
row("C1 tag(s) + 1; m: tag(::S) within", sz3, Tuple{S3}, w3, m3, Int, sz3(S3(3)))

# control C2: the first review's J1: the judge refuses, rightly
struct S4 end
helper4(x) = 1
sz4(s::S4) = helper4(s)
Base.infer_return_type(sz4, Tuple{S4})
w4 = Base.get_world_counter()
helper4(::S4) = "one"
m4 = which(helper4, Tuple{S4})
row("C2 helper(s); m: helper(::S) = \"one\"", sz4, Tuple{S4}, w4, m4, Int, sz4(S4()))
