# W-194 (gate n120): a package whose precompile statements reach recursions over growing types: a tuple's length
# (JuliaLang/julia#57873), two methods that call each other with a longer tuple, and a union that grows by a component.
# Its package image is written by `compile_and_emit_native`, through the build's queue.
module PkgGrow
function tt(a::Vector{String}, pref)
    ret = String[]
    for j in a
        append!(ret, tt(a[2:end], (pref..., "")))
    end
    return ret
end
mutual_f(a::Vector{Int}, pref) = isempty(a) ? length(pref) : mutual_g(a[2:end], (pref..., 1))
mutual_g(a::Vector{Int}, pref) = isempty(a) ? length(pref) : mutual_f(a[2:end], (pref..., 2.0))
grow(::Type{T}, ::Val{N}, n::Int) where {T, N} = n <= 0 ? 0 : grow(Union{T, Val{N}}, Val(N + 1), n - 1) + 1
precompile(tt, (Vector{String}, Tuple{String}))
precompile(mutual_f, (Vector{Int}, Tuple{Int}))
precompile(grow, (Type{Int}, Val{1}, Int))
end
