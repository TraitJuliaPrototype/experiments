# each trait's operations with Self = a union: every pair of parts has a method, and its result is one of the union's
using TraitWorld
const TW = TraitWorld
vals(U) = [T === String ? "b" : T === Missing ? missing : T(2) for T in Base.uniontypes(U)]
two = Dict(:Additive=>[+,-], :Arithmetic=>[*], :Comparable=>[isless,isequal], :Equatable=>[==], :IntegerLike=>[<=], :FloatLike=>[/,<,<=,max,min,hypot])
bool = Set{Any}([isless,isequal,==,<,<=])
one1 = Dict(:Additive=>[-,zero], :Arithmetic=>[one, x->oftype(x,1)], :FloatLike=>[inv,abs,sign,sqrt,float,eps,typemax,abs2,x->x^2])
typ = Dict(:Additive=>[zero], :Arithmetic=>[one, T->convert(T,1)], :FloatLike=>[eps,typemax,T->convert(T,1.0)])
int = Dict(:IntegerLike=>[+,-,*], :FloatLike=>[<,==,max,min])
ups = Dict(:Equatable=>[:Equatable], :Comparable=>[:Comparable], :Arithmetic=>[:Additive,:Arithmetic], :IntegerLike=>[:Additive,:Arithmetic,:Equatable,:Comparable,:IntegerLike], :FloatLike=>[:Additive,:Arithmetic,:Equatable,:Comparable,:FloatLike])
function try1(bad, U, name, f, R, args...)
    r = try Base.invokelatest(f, args...) catch e; push!(bad, "$name$(map(x->x isa Type ? x : typeof(x), args)) raises $(typeof(e))"); return end
    r isa R || push!(bad, "$name$(map(typeof, args)) gives a $(typeof(r))")
end
nm(f) = string(f)
for (U, Xs) in (Union{Int,Float64}=>[:Equatable,:Comparable,:Arithmetic], Union{Int,UInt8}=>[:IntegerLike,:Arithmetic], Union{Float64,Float32}=>[:FloatLike,:Arithmetic,:Comparable], Union{Int,String}=>[:Equatable,:Comparable], Union{Missing,Float64}=>[:Equatable,:Comparable,:Arithmetic])
    X0 = Dict(:Equatable=>Base.Equatable,:Comparable=>Base.Comparable)
    for X in Xs
        XT = get(X0, X, nothing); XT === nothing && (XT = getfield(TW, X))
        bad = String[]; vs = vals(U)
        for Y in ups[X]
            for f in get(two,Y,[]), a in vs, b in vs; try1(bad,U,nm(f),f, f in bool ? Bool : U, a, b); end
            for f in get(one1,Y,[]), a in vs; try1(bad,U,nm(f),f,U,a); end
            for f in get(typ,Y,[]); try1(bad,U,nm(f),f,U,U); end
            for f in get(int,Y,[]), a in vs; try1(bad,U,nm(f),f, f in bool ? Bool : (Y===:IntegerLike ? XT : U), a, 3); end
        end
        println(rpad("$U at $X",38), " by its parts: ", rpad(string(U <: XT),6), " by the contract: ", isempty(bad) ? "holds" : "fails: " * join(first(unique(bad),4), "; "))
    end
end
