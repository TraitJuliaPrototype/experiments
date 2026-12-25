# randimg.jl <seed> <order>: the packages of genimg.jl loaded in the order given (as `A,U,L1,L2`); after each load every caller's code that holds, of whichever image, is asked whether its lookup
# finds the methods it recorded (as rand.jl). LOST: code of an image that does not hold after its own load though its lookup finds the same methods.
using TraitWorld; Base.CoreLogging.disable_logging(Base.CoreLogging.Error); include("gen.jl")
seed = ARGS[1]; order = split(ARGS[2], ","); mod(n) = Symbol("Rd$seed$n"); const NL = countlines(joinpath(ENV["PKD"], "lookups-$seed.txt")); const LK = readlines(joinpath(ENV["PKD"], "lookups-$seed.txt"))
stale = loose = lost = ended = early = 0; dead = IdSet{Any}(); seen = IdSet{Any}(); done = String[]
for n in order
    Core.eval(Main, Meta.parse("using $(mod(n))")); push!(done, n); A = Base.invokelatest(getglobal, Main, mod("A")); ev(s) = Core.eval(A, Meta.parse(s))
    for p in done, i in 1:NL
        p in ("A", "U", "V") || continue
        M = Base.invokelatest(getglobal, Main, mod(p)); f = Symbol(lowercase(p), i); Base.invokelatest(isdefined, M, f) || continue
        for c in Base.invokelatest(codes, Base.invokelatest(getglobal, M, f))
            (c in dead || c.min_world == 1) && continue
            d = Base.invokelatest(diff, c); new = !(c in seen); push!(seen, c)
            if !holds(c); push!(dead, c); global ended += 1; new && d === nothing && (global lost += 1; haskey(ENV, "LOST") && println("LOST $p$(LK[i])")); !new && d === nothing && (global early += 1); continue; end
            d === nothing && continue
            g = Any[]; for t in GROUND; try push!(g, ev(t)); catch; end; end
            cs = Any[]; for t in ("typeof(g$i)", "Fn$i{D1}", "Fn$i{D2}", "Fn$i{Int}", "Type{W$i}", "Type{W$i{D1}}", "Type{D1}"); try push!(cs, ev(t)); catch; end; end
            w = nothing; for m in d[2]; w === nothing && (w = Base.invokelatest(witness, d[1], m, g, cs)); end
            push!(dead, c); w === nothing ? (global loose += 1) : (global stale += 1; println("STALE seed $seed order ", ARGS[2], " after $n: code of $p, ", LK[i], "\n    ", w, " | ", first(Base.invokelatest(changed, c), 300)))
        end
    end
end
println("seed $seed order $(ARGS[2]) codes $(length(seen)) lost $lost ended $ended early $early loose $loose stale $stale")
