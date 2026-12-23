# points 2 and 4: calls of Julia's at constants, what the check says against what a run does.
# (a) every argument a constant: an accepted entry whose run raises a MethodError is a wrong acceptance (every run of it raises);
# (b) one argument the entry's, the rest constants: the entry's result type holds the run's value.
using TraitWorld
const B = TraitWorld.Bounds
fs = [:+, :-, :*, :/, :÷, :%, :^, ://, :(==), :(<), :isless, :isequal, :max, :min, :mod, :rem, :div, :fld, :cld, :gcd, :lcm, :divrem, :minmax, :abs, :sign, :sqrt, :exp, :log, :inv, :factorial, :binomial, :isodd, :iseven, :ispow2,
      :nextpow, :prevpow, :trailing_zeros, :count_ones, :bitstring, :hash, :float, :complex, :real, :imag, :conj, :numerator, :widen, :zero, :one, :oneunit, :typemax, :typemin, :eps, :promote, :promote_type, :convert, :round, :floor, :ceil, :trunc,
      :string, :repr, :Symbol, :length, :ncodeunits, :sizeof, :first, :last, :getindex, :get, :haskey, :in, :keys, :values, :pairs, :eltype, :ndims, :size, :axes, :isempty, :only, :reverse, :sum, :prod, :maximum, :minimum, :extrema, :any, :all, :tuple,
      :map, :ntuple, :foldl, :reduce, :mapreduce, :collect, :vcat, :merge, :getproperty, :getfield, :setindex, :tail, :front, :uppercase, :lowercase, :startswith, :occursin, :split, :join, :strip, :repeat, :parse, :tryparse, :codepoint, :isascii,
      :digits, :ifelse, :xor, :!, :&, :|, :<<, :>>, :clamp, :muladd, :fma, :cmp, :identity, :something, :coalesce, :isnothing, :iterate, :step, :range, :fill, :zeros, :similar, :broadcast, :literal_pow, :Val, :Int, :Float64, :String, :UInt8, :Char,
      :Rational, :Pair, :typejoin, :fieldtype, :fieldnames, :nameof, :supertype, :checkbounds, :checkindex, :to_index, :lastindex, :firstindex, :eachindex, :structdiff, :rationalize, :hypot, :signbit, :copysign, :flipsign, :invmod, :powermod, :zip, :enumerate, :filter]
vals = Any[1, -1, 0, 3, 2.5, "a", :n, 'c', true, nothing, (1, "a"), (a = 1, b = "b"), 1:3, Int, String, missing, (), 0x01, 1//2, 1.5f0, +, "12", (2, 3)]
part, parts = parse.(Int, ARGS[1:2])
import Random
rng = Random.MersenneTwister(7)
sample(xs, n) = length(xs) <= n ? xs : xs[Random.randperm(rng, length(xs))[1:n]]
calls = Any[]
for f in fs
    isdefined(Base, f) || continue
    f === :literal_pow && (append!(calls, Any[(f, (+, a, b)) for a in vals[1:5] for b in (Val(2), Val(-1))]); continue)
    append!(calls, Any[Core.svec(f, (a,)) for a in vals])
    append!(calls, Any[Core.svec(f, x) for x in sample(vec(Any[(a, b) for a in vals, b in vals]), 160)])
    append!(calls, Any[Core.svec(f, x) for x in sample(vec(Any[(a, b, c) for a in vals, b in vals, c in vals]), 60)])
end
calls = calls[part:parts:end]
const V = vals
big(as) = any(a -> a isa Int && a > 100, as)
nc = nm = nwa = nrt = npass = nfr = 0
kinds = Dict{String,Int}()
lit(a) = (i = findfirst(v -> v === a, V); i === nothing ? QuoteNode(a) : :($(QuoteNode(a))))
n = 0
for chunk in Iterators.partition(calls, 150)
    global n += 1
    M = Module(Symbol(:F, n)); Core.eval(Main, :(const $(nameof(M)) = $M)); Core.eval(M, :(using TraitWorld)); Core.eval(M, :(@trait_module))
    ents = Any[]
    for (k, (f, as)) in enumerate(chunk)
        fr = GlobalRef(Base, f)
        ea = Symbol(:a, k); Core.eval(M, :($ea() = $fr($(map(lit, as)...)))); push!(ents, (Base.invokelatest(getglobal, M, ea), f, as, nothing))
        i = 1 + k % length(as); T = typeof(as[i]); (T <: Type || T.name.wrapper === typeof(+)) && continue
        eb = Symbol(:b, k); Core.eval(M, :($eb(x::$T) = $fr($([j == i ? :x : lit(a) for (j, a) in enumerate(as)]...)))); push!(ents, (Base.invokelatest(getglobal, M, eb), f, as, i))
    end
    ms = Method[only(methods(x[1])) for x in ents]
    t0 = time(); r = Base.invokelatest(B.check_bounds, M; ms, root = M); println(stderr, "chunk ", n, ": ", length(ents), " entries, ", round(time() - t0; digits = 1), " s")
    byM = IdDict{Any,Any}(v.method => v for v in r.verdicts)
    for ((e, f, as, i), m) in zip(ents, ms)
        v = byM[m]
        val = err = nothing
        haskey(ENV, "SAY") && println(stderr, f, repr.(as), i)
        try val = Base.invokelatest(e, (i === nothing ? () : (as[i],))...) catch ex; err = ex end
        global nc += 1; v.verdict === :pass && (global npass += 1)
        call = string(f, "(", join(repr.(as), ", "), ")", i === nothing ? "" : "  argument $i typed")
        if err isa MethodError
            i === nothing && (global nm += 1)
            if v.verdict === :pass
                i === nothing && (global nwa += 1)
                println(i === nothing ? "WRONG ACCEPTANCE  " : "some run raises   ", call, "  ", first(replace(sprint(showerror, err), r"\s+" => " "), 120))
            end
        elseif err === nothing
            typeof(val) <: v.rt || val isa v.rt || (global nrt += 1; println("WRONG RESULT TYPE ", call, "  ", v.rt, " against ", typeof(val)))
            if i === nothing && v.verdict !== :pass
                global nfr += 1; kinds[string(first(v.faults).kind)] = get(kinds, string(first(v.faults).kind), 0) + 1
                first(v.faults).kind === :nomethod && println("false refusal     ", call, "  ", first(string(first(v.faults).what), 200))
            end
        end
    end
end
println("fuzz $part/$parts: $nc entries, $npass pass; constants only: $nm raise a MethodError, $nwa WRONG ACCEPTANCES, $nfr right ones refused $kinds; $nrt wrong result types")
