# X9 (the review of FT-S1): a value computed from the variable's layout, dispatched on (a Holy trait by `Val`). No branch
# folds; the call `_f(Val{false}(), x)` is uniform at its own arguments. At `T = Float64` the other method runs.
(id = "X9", way = "reflection into a value: _f(Val(isbitstype(T)), x)", finding = "FT-S1 review", expect = :refuse,
 package = raw"""
module MR_PX9
using TraitWorld
@enforce_fully_typed @trait_module
export bitsy
only_int(a::Int) = a
_f(::Val{true}, x) = only_int(x)
_f(::Val{false}, x) = 0
function bitsy(x::T)::Int where {T}
    return _f(Val(isbitstype(T)), x)
end
end
""",
 program = raw"""
module MR_ProgX9; using ..MR_PX9; main(args::Vector{String}) = bitsy(Float64(length(args))); end
""",
 check = (:fully_typed, :MR_ProgX9))
