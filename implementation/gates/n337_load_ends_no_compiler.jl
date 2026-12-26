# n337 (finding 1015): methods a package writes for arrays of its own end next to none of the compiler's own code. A variable that a closure captures and that is assigned more than once is a
# box: what is called with it has no type, and a package's method of such a call ends the code. The compiler infers through its closures, so one box ends all of inference.
include(joinpath(@__DIR__, "util.jl"))
const Cm = Base.Compiler
incomp(m::Module) = (while true; m === Cm && return true; p = parentmodule(m); p === m && return false; m = p; end)
isbox(x) = x isa Expr && ((x.head === :call && length(x.args) == 1 && (x.args[1] == GlobalRef(Core, :Box) || x.args[1] === Core.Box)) || any(isbox, x.args))
code = Core.CodeInstance[]; boxes = Dict{Symbol,Int}()
Base.visit(Core.methodtable) do m
    m isa Method && incomp(m.module) || return
    isdefined(m, :source) && (k = count(isbox, Base.uncompressed_ast(m).code); k > 0 && (boxes[m.name] = get(boxes, m.name, 0) + k))
    for mi in Base.specializations(m); isdefined(mi, :cache) || continue; ci = mi.cache
        while true; ci.owner === nothing && ci.max_world == typemax(UInt) && push!(code, ci); isdefined(ci, :next) || break; ci = ci.next; end; end
end
struct Zs{T,N} <: AbstractArray{T,N}; n::NTuple{N,Int}; end
Base.size(z::Zs) = z.n; Base.getindex(z::Zs{T}, i::Int...) where {T} = zero(T)
Base.Array{T,N}(z::Zs{V,N}) where {T,V,N} = zeros(T, z.n)
Base.convert(::Type{Array{T,N}}, z::Zs{V,N}) where {T,V,N} = zeros(T, z.n)
Base.convert(::Type{SL}, z::Zs{T,1}) where {T,SL<:AbstractRange} = z.n[1]:-1:1
Base.sort!(z::Zs; kw...) = z; Base.vec(z::Zs{T}) where {T} = Zs{T,1}((length(z),)); Base.in(x, z::Zs) = iszero(x); Base.IteratorSize(::Type{<:Zs{T,N}}) where {T,N} = Base.HasShape{N}()
ended = count(ci -> ci.max_world != typemax(UInt), code)
println("the compiler's boxed captures: ", join(sort!(["$k $v" for (k, v) in boxes]), ", "))
println("pieces of the compiler's code that ended: ", ended, " of ", length(code))
ended <= 60 ? println("PASS") : (println("FAIL: more than 60"); exit(1))
