# Gate (W-179, compiler §1.2, C-130): a later `public` or `export` of an owner-only function ends the code that
# relied on the status: code compiled by facts that called it at an abstract signature, in the owner's module
# and in another; a function that was public already, or of a module without the option, ends nothing.
include("util.jl")
function native_ci(f, T)
    mi = Base.method_instance(f, T)
    ci = isdefined(mi, :cache) ? mi.cache : nothing
    while ci !== nothing
        ci.owner === nothing && return ci
        ci = isdefined(ci, :next) ? ci.next : nothing
    end
    return nothing
end
live(f, T) = (ci = native_ci(f, T); ci !== nothing && ci.max_world == typemax(UInt))
module OA
Base.Experimental.@compiler_options facts=true owner_only=true
f(x) = 1
k(x) = 2
public k
@noinline g(v::Vector{Any}) = f(v[1]) + 0
@noinline gk(v::Vector{Any}) = k(v[1]) + 0
e(x) = 3
@noinline ge(v::Vector{Any}) = e(v[1]) + 0
end
module OB
Base.Experimental.@compiler_options facts=true
import ..OA
@noinline h(v::Vector{Any}) = OA.f(v[1]) + 0
end
@assert OA.g(Any[1]) == 1 && OB.h(Any[1]) == 1 && OA.gk(Any[1]) == 2 && OA.ge(Any[1]) == 3
@assert live(OA.g, (Vector{Any},)) && live(OB.h, (Vector{Any},)) && live(OA.gk, (Vector{Any},))
@assert Core.Compiler.is_owner_only(typeof(OA.f)) && !Core.Compiler.is_owner_only(typeof(OA.k))
Core.eval(OA, Expr(:public, :f))
@assert !Core.Compiler.is_owner_only(typeof(OA.f))
@assert !live(OA.g, (Vector{Any},)) "the owner's caller kept its code"
@assert !live(OB.h, (Vector{Any},)) "another module's caller kept its code"
@assert live(OA.gk, (Vector{Any},)) "a caller of a function public already lost its code"
Core.eval(OA, :(export e))
@assert !live(OA.ge, (Vector{Any},)) "export: the caller kept its code"
# the call works after, and sees a method another module may now add
OB.eval(:(OA.f(x::Int) = 10))
@assert OA.g(Any[1]) == 10 && OB.h(Any[1]) == 10
println("n65_owner_only_public: OK")
