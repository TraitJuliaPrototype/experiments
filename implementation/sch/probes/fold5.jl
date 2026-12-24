# fold5.jl: why the call of a `:foldable` function is not evaluated: the compiler's own functions, with prints
using TraitWorld
module T; using TraitWorld; @trait_module
f9(::Type{S}) where S = (c = Any[]; for n in fieldnames(S); push!(c, Base.nonmissingtype(fieldtype(S, n))); end; length(c))
Base.@assume_effects :foldable f9a(::Type{S}) where S = (c = Any[]; for n in fieldnames(S); push!(c, Base.nonmissingtype(fieldtype(S, n))); end; length(c))
Base.@assume_effects :foldable g1a(::Type{S}) where S = (c = Any[]; for n in fieldnames(S); push!(c, fieldtype(S, n)); end; length(c))
end
struct A; a::Union{Missing,Int}; b::String; end
const CC = Base.Compiler
Core.eval(CC, quote
    function add_remark!(::NativeInterpreter, sv::InferenceState, s)
        ccall(:jl_safe_printf, Cvoid, (Cstring, Cstring...), "  remark: %s\n", string(s)::String)
    end
end)
let src = read(joinpath(ENV["CSRC"], "abstractinterpretation.jl"), String)
    i = findfirst("function concrete_eval_eligible(", src)[1]
    ex = Meta.parse(src, i)[1]
    ex.args[1].args[1] = :elig_old
    Core.eval(CC, ex)
    Core.eval(CC, :(function concrete_eval_eligible(interp::AbstractInterpreter, @nospecialize(f), result::MethodCallResult, arginfo::ArgInfo, sv::AbsIntState)
        r = elig_old(interp, f, result, arginfo, sv)
        r === :concrete_eval || ccall(:jl_safe_printf, Cvoid, (Cstring, Cstring...), "  not evaluated: %s\n", string(f, " ", r, " edge ", result.edge !== nothing, " ", result.effects, " const args ", is_all_const_arg(arginfo, 2)))
        return r
    end))
end
Core.eval(CC, :(function evaluate_total(interp::AbstractInterpreter, world::UInt, args::Vector{Any})
    for k = 1:2
        asked = ccall(:jl_membership_asked, Csize_t, ())
        rt = try
            Const(Core._call_in_world_total(world, args...))
        catch
            Bottom
        end
        n = Int(ccall(:jl_membership_asked, Csize_t, ()) - asked)
        ccall(:jl_safe_printf, Cvoid, (Cstring, Cstring...), "  evaluate_total: %s\n", string(k, " asked ", n, " bottom ", rt === Bottom))
        (closed_program(interp) || n == 0) && return rt
    end
    return nothing
end))
e1() = Val(T.f9a(A)); e2() = Val(T.g1a(A))
for e in (e2, e1)
    println(e); flush(stdout)
    mi = Base.method_instance(e, Tuple{})
    println(CC.typeinf_type(CC.NativeInterpreter(), mi))
end
