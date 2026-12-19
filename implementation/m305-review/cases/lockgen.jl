# Termination, a member reached under a runtime lock: a generated function's generator calls the method at the set at
# a member one level deeper (it runs in the expansion, inside inference, so dispatch takes the locked path: the member
# runs and is queued whatever the bound). The check of GW^k infers `gnext` at GW^k, whose code calls `deeper` at GW^k:
# its expansion dispatches at GW^(k+1). In plain Julia the expansion returns 2 and the program 2.
struct GW{P}; x::Int; end             # the parameter is a phantom: a member at any depth from an Int
gsz(::GW) = 1
@generated function deeper(w::GW{P}) where {P}
    n = gtwice(GW{GW{P}}(1))          # runs in the expansion: a member one level deeper
    return :($n)
end
gnext(w::GW) = D[] ? deeper(w) : 0
@implement Grow GW{P} where {P}
act() = gtwice(GW{Int}(1))
