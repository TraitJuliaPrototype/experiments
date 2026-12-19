# The baseline of lockgen and foldgrow: the same code with no trait (vanilla Julia): each returns 2.
struct GW{P}; x::Int; end
gsz(::GW) = 1
gtwice(x) = 2 * gsz(x)
@generated function deeper(w::GW{P}) where {P}
    n = gtwice(GW{GW{P}}(1))
    return :($n)
end
Base.@assume_effects :foldable deeper2(::Type{W}) where {W} = gtwice(GW{W}(1))
println("generator: ", deeper(GW{Int}(1)), "; foldable: ", deeper2(GW{Int}), "; folded at a constant: ",
        (() -> deeper2(GW{GW{Int}}))())
