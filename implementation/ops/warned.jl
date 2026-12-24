# warned.jl : finding 679. A trait under `FloatLike` that states nothing: the runtime's warnings at its declaration, and whether any call they name is ambiguous.
using TraitWorld
module Under; using TraitWorld; @trait Sub <: FloatLike; @implement Sub Float64; @implement Sub Float32; end
xs = Any[1.5, 1.5f0, Dynamic{Under.Sub}(1.5), Dynamic{Under.Sub}(1.5f0), Dynamic{FloatLike}(1.5), Dynamic{Comparable}(1.5), Dynamic{Base.Equatable}(1.5), Compiled{Under.Sub}(1.5), Compiled{FloatLike}(1.5f0)]
n = Dict("right" => 0, "ambiguous" => 0, "other" => 0)
for f in (==, isequal), a in xs, b in xs
    r = try f(a, b) === true ? "right" : "other" catch e; e isa MethodError && occursin("ambiguous", sprint(showerror, e)) ? "ambiguous" : (println(f, " ", typeof(a), " ", typeof(b), " ", first(sprint(showerror, e), 200)); "other") end
    n[r] += 1
end
println("CALLS ", n)
