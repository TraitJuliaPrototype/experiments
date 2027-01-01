# Which of the methods of gate n337 ends the compiler's own code, and through which call: the edges of each that ends more than three pieces.     julia who_ends_the_compiler.jl
const Cm = Base.Compiler
incomp(m::Module) = (while true; m === Cm && return true; p = parentmodule(m); p === m && return false; m = p; end)
code = Core.CodeInstance[]
Base.visit(Core.methodtable) do m
    m isa Method && incomp(m.module) || return
    for mi in Base.specializations(m); isdefined(mi, :cache) || continue; ci = mi.cache
        while true; ci.owner === nothing && ci.max_world == typemax(UInt) && push!(code, ci); isdefined(ci, :next) || break; ci = ci.next; end; end
end
struct Zs{T,N} <: AbstractArray{T,N}; n::NTuple{N,Int}; end
defs = [
 :(Base.size(z::Zs) = z.n), :(Base.getindex(z::Zs{T}, i::Int...) where {T} = zero(T)),
 :(Base.Array{T,N}(z::Zs{V,N}) where {T,V,N} = zeros(T, z.n)),
 :(Base.convert(::Type{Array{T,N}}, z::Zs{V,N}) where {T,V,N} = zeros(T, z.n)),
 :(Base.convert(::Type{SL}, z::Zs{T,1}) where {T,SL<:AbstractRange} = z.n[1]:-1:1),
 :(Base.sort!(z::Zs; kw...) = z), :(Base.vec(z::Zs{T}) where {T} = Zs{T,1}((length(z),))), :(Base.in(x, z::Zs) = iszero(x)),
 :(Base.IteratorSize(::Type{<:Zs{T,N}}) where {T,N} = Base.HasShape{N}())]
for d in defs
    n0 = count(ci -> ci.max_world != typemax(UInt), code)
    log = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1)
    Core.eval(Main, d)
    ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
    n1 = count(ci -> ci.max_world != typemax(UInt), code)
    println("== ", first(split(string(d), '\n'), 1), "   ended ", n1 - n0)
    n1 - n0 > 3 && for x in Iterators.take(log, 60); println("    ", first(replace(string(x), '\n' => ' '), 260)); end
end
