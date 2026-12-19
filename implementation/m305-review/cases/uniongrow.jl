# Termination, growth through a union parameter: UW{T} reaches UW{Union{T, Vector{T}}} (UW's field does not use T, so
# every UW{…} is concrete).
struct UW{T}; x::Int; end
gsz(::UW) = 1
gnext(w::UW{T}) where {T} = D[] ? gtwice(UW{Union{T, Vector{T}}}(w.x)) : 0
@implement Grow UW{T} where {T}
act() = gtwice(UW{Int}(1))
