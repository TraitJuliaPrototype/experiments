# K8 (findings 380, 355: another owner's call typed at the constants its caller knows; from ../../ne8-locate/rows): K6 at an open value: a field of a struct family
(id = "K8", way = "K6 at an open value: a field of a struct family", finding = "ne8-locate, 380", expect = :refuse,
 package = raw"""
module N8_K8
using TraitWorld
@enforce_fully_typed @trait_module
export k8
mutable struct Gec{T}; n::Int; s::String; x::T; end
function k8(x::T)::Int where {T}
    r = Gec{T}(1, "a", x)
    r.n = "one"
    return 0
end
end
""",
 program = raw"""
module N8_ProgK8; using ..N8_K8; main(args::Vector{String}) = k8(length(args)); end
""",
 check = (:holds, "try N8_K8.k8(1) == 0 catch; false end"))
