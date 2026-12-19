# W-195a review: open issue 308 (a) at run time. The stage's shape (`../w195a/probes/p308_nospecialize.jl`): a fully
# typed `ft2` calls `h(sin, x)`, `h`'s function argument `@nospecialize`. Printed, on any tree (vanilla too):
# - the instance `ft2`'s compiled code calls (its LLVM's call of a `j_h_…` and that instance's signature);
# - whether that instance's own optimized code holds a generic call of `f` (`code_typed` at it);
# - the bytes `ft2` allocates per call: a call that dispatches boxes its Float64 result; against a control `ft3` whose
#   `h3` specializes on its function argument.
# On the trait design's tree also: `ft2`'s bits and record (as the stage's probe prints them).
#     julia p308x.jl
using InteractiveUtils
@noinline h(@nospecialize(f::Function), x) = f(x)
@noinline h3(f::F, x) where {F<:Function} = f(x)
const design = isdefined(Base, :Compiler) && isdefined(Base.Compiler, :call_record)
if design
    eval(Base.pushmeta!(:(ft2(x::Vector{Float64}) = h(sin, x[1])), :fully_typed_warn))
else
    ft2(x::Vector{Float64}) = h(sin, x[1])
end
ft3(x::Vector{Float64}) = h3(sin, x[1])
const xs = [1.0]
ft2(xs); ft3(xs)
println("julia ", Base.GIT_VERSION_INFO.commit_short)
ll = sprint(code_llvm, ft2, (Vector{Float64},))
println("ft2's LLVM calls: ", join(unique(m.match for m in eachmatch(r"j_h_[0-9]+|jl_apply_generic|ijl_apply_generic|jl_invoke|ijl_invoke", ll)), ", "))
for mi in Base.specializations(only(methods(h)))
    mi isa Core.MethodInstance || continue
    ci = mi.cache
    println("h's instance ", mi.specTypes, ": compiled ", ci.invoke != C_NULL)
end
ct = code_typed(h, (Function, Float64))[1].first
println("h at (Function, Float64), optimized: ", join([string(st) for st in ct.code if Meta.isexpr(st, :call) || Meta.isexpr(st, :invoke)], "; "))
println("bytes per call: ft2 ", (@allocated ft2(xs)), ", ft3 (specialized control) ", (@allocated ft3(xs)))
if design
    CC = Base.Compiler
    mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(ft2), Vector{Float64}}, 1, Base.get_world_counter())))
    ci = mi.cache
    while !(ci.owner === nothing && ci.max_world == typemax(UInt)); ci = ci.next; end
    e = CC.decode_effects(ci.ipo_purity_bits)
    println("ft2's bits: nortsite ", CC.is_nortsite(e), " nodyncall ", CC.is_nodyncall(e))
    rec = CC.call_record(ci)
    rec === nothing || for r in rec.rows
        println("  ft2's row ", r.pc, " kind ", r.kind, " flags ", string(r.flags; base = 16), " below ", r.below, " targets ", r.targets)
    end
end
