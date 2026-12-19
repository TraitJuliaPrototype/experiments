# As lockgen, with the expansion's error printed.
struct GW{P}; x::Int; end
gsz(::GW) = 1
@generated function deeper(w::GW{P}) where {P}
    n = try
        gtwice(GW{GW{P}}(1))
    catch e
        Core.println("expansion at GW{", P, "}: ", typeof(e), ": ", sprint(showerror, e))
        rethrow()
    end
    return :($n)
end
gnext(w::GW) = D[] ? deeper(w) : 0
@implement Grow GW{P} where {P}
act() = gtwice(GW{Int}(1))
