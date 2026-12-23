using TraitWorld
module M
o(x) = 1
e(x::Int; k::Int = 1, j = o(k)) = k + x
g(x::T; k::S = 1, m) where {T, S<:Real} = k
s(x, ys::Int...; a = 1, kw...) = length(kw)
d(; z::Union{Int,Nothing} = nothing, w::Vector{T} = Int[]) where {T} = z
q(x::Int, y::Int = 2; k::Int = 1) = k
end
for f in (M.e, M.g, M.s, M.d, M.q)
    println("=== ", f)
    Base.visit(Core.methodtable) do m
        m isa Method && m.module === M || return
        occursin("#" * string(nameof(f)) * "#", string(m.name)) && println("body ", m.name, " ", m.sig, " nospec ", m.nospecialize, " ", Base.method_argnames(m))
        u = Base.unwrap_unionall(m.sig)
        if u.parameters[1] === typeof(Core.kwcall) && u.parameters[3] === typeof(f)
            println("kwcall ", m.sig, " ", TraitWorld.check_signature(m).sig, " ", TraitWorld.check_signature(m).unhandled, " kwarg_decl ", Base.kwarg_decl(m)); println(Base.uncompressed_ast(m))
        end
        u.parameters[1] === typeof(f) && println("pos ", m.sig, " ", Base.kwarg_decl(m), " bodyfunction ", Base.bodyfunction(m))
    end
end
