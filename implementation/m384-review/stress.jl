# E-780: random lists as loaded, then random insertions of both kinds, each list compared with its index and with a
# model after every step. `stress.jl threads`: the same insertions made by all threads at once.
include("../m384/layout.jl")
using Random, Cm384r; const C = Cm384r
const THREADED = get(ARGS, 1, "") == "threads"
THREADED || @eval using Dm384r, Em384r
const SHOW = Ref(0); const BAD = Ref(0); const STEPS = Threads.Atomic{Int}(0)
bad(xs...) = (BAD[] += 1; (SHOW[] += 1) <= 12 && println("  FAULT ", xs...))
get_or_insert(m::Method, @nospecialize(S)) = ccall(:jl_specializations_get_linfo, Ref{Core.MethodInstance}, (Any, Any, Any), m, S, Core.svec())
sigtype(@nospecialize(f), s, i) = Tuple{typeof(f),C.typ(s, i)}
insts(m) = (s = m.specializations; s isa Core.MethodInstance ? Core.MethodInstance[s] : Core.MethodInstance[x for x in s if x !== nothing])
shape(m) = (s = m.specializations; s isa Core.MethodInstance ? "single" : s === Core.svec() ? "empty" :
    (h = count(x -> x !== nothing && Layout.hashof(x) != 0, s); n = count(x -> x !== nothing && Layout.hashof(x) == 0, s); string(h == 0 ? "" : h == 1 ? "1H" : "H", length(s) - h - n, ".", n == 0 ? "" : n == 1 ? "1N" : "N")))
function onelist(k, rng, shapes)
    f = Base.invokelatest(getfield, C, Symbol(:f, k)); m = only(methods(f))
    shapes[shape(m)] = get(shapes, shape(m), 0) + 1
    had = insts(m); model = Dict{Tuple{Symbol,Int},Core.MethodInstance}(); mine = 0
    for (s, i) in unique(C.MADE[k])          # as loaded: what the package made less the stand-ins
        S = sigtype(f, s, i); j = findfirst(mi -> mi.specTypes == S, had)
        stand = s in (:S, :Z) && get(ENV, "M384R_NONE", "") != "1"
        stand == (j === nothing) || bad("f$k: ($s, $i) ", stand ? "is" : "is not", " in the image")
        j === nothing || (model[(s, i)] = had[j])
    end
    others = length(had) - length(model)      # of the images on top
    THREADED && others != 0 && !haskey(ENV, "M384R_SYSIMG") && bad("f$k: $others instances nobody made")
    x = Layout.faults(m); isempty(x) || bad("f$k as loaded (", shape(m), "): ", join(x, "; "))
    p = rand(rng, (0.0, 0.1, 0.5, 0.9, 1.0))
    plan = [(rand(rng) < p ? :N : :H, 1000 + rand(rng, 1:60)) for _ in 1:70]
    if THREADED
        nt = Threads.nthreads(); got = [Tuple{Tuple{Symbol,Int},Core.MethodInstance}[] for _ in 1:nt]
        Threads.@threads :static for t in 1:nt
            for q in shuffle(Xoshiro(t), plan); push!(got[t], (q, get_or_insert(m, sigtype(f, q...)))); Threads.atomic_add!(STEPS, 1); end
        end
        for g in got, (q, mi) in g
            get!(model, q, mi) === mi || bad("f$k: two instances for $q")
        end
        x = Layout.faults(m); isempty(x) || bad("f$k after the threads: ", join(x, "; "))
    else
        for (j, q) in enumerate(plan)
            mi = get_or_insert(m, sigtype(f, q...)); STEPS[] += 1
            get!(model, q, mi) === mi || bad("f$k step $j: a second instance for $q")
            x = Layout.faults(m); isempty(x) || (bad("f$k step $j $q: ", join(x, "; ")); break)
        end
    end
    now = IdSet{Any}(insts(m)); n = length(insts(m))
    n == length(model) + others && all(mi -> mi in now, values(model)) && all(mi -> mi in now, had) ||
        bad("f$k: ", n, " in the list, ", length(model) + others, " made; loaded ones lost: ", count(mi -> !(mi in now), had))
end
function main()
    rng = Xoshiro(7); shapes = Dict{String,Int}()
    for k in 1:C.NF; onelist(k, rng, shapes); end
    println("shapes as loaded: ", join(sort!([string(k, " x", v) for (k, v) in shapes]), ", "))
    for h in (:h1, :h2)
        m = only(methods(getfield(C, h))); held = getfield(C, h == :h1 ? :HELD1 : :HELD2)
        println(h, ": a stand-in's instance the image reaches is found by a lookup: ", Layout.lookup(m, held.specTypes) === held)
    end
    println(STEPS[], " insertions, ", Threads.nthreads(), " threads, ", BAD[], " faults")
    isempty(Layout.walk("every method")) || (BAD[] += 1)
    println(BAD[] == 0 ? "STRESS: OK" : "STRESS: FAILED")
end
using Base: IdSet
Base.invokelatest(main)
