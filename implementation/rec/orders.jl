# orders.jl ports|comp session|check <orders> [entries at most] : half 2's count. The entries: for the ports, the instances of their modules' methods that their images hold (at concrete
# types); for comp, the 30 calls across its packages (../ord/permute.jl). Each order infers them all into an empty cache of its own (an owner of its own: nothing the session or an image
# inferred is read), as a session does (each method by its policy), or as a program's check does (a closed build's rules). Order 0 as listed, the others at random. Then every instance's
# type and the bits a verdict rests on, over the orders; each entry also alone, in an empty cache.
using Random
const SET, MODE = ARGS[1], ARGS[2]; const NO = parse(Int, ARGS[3]); const MAX = length(ARGS) > 3 ? parse(Int, ARGS[4]) : 400
const CC = Base.Compiler
const MODS = Module[]
if SET == "ports"
    @eval using TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations
    for (k, m) in Base.loaded_modules; k.name in ("TraitCSV", "TraitTables", "TraitMakie", "TraitDifferentialEquations", "ODECore") && push!(MODS, m); end
else
    s = readlines(joinpath(@__DIR__, "../ord/permute.jl")); i = findfirst(startswith("c1(v)"), s); j = findfirst(startswith("order = "), s)
    @eval using Uncertain, RingBuffers, SortedMaps, Numerics, TextTables
    include_string(Main, "const M = Measurement{Float64}; const V = Vector{M}; const X = Vector{Float64}; const RB = RingBuffer{M}\n" * join(s[i:j-1], "\n"))
    append!(MODS, [Uncertain, RingBuffers, SortedMaps, Numerics, TextTables])
end
const TW = let r = nothing; for (k, m) in Base.loaded_modules; k.name == "TraitWorld" && (r = m); end; r; end
within(m, r) = m === r || (parentmodule(m) !== m && within(parentmodule(m), r))
function entries()
    SET == "comp" && return Core.MethodInstance[Base.method_instance(c[1], c[2:end]) for c in calls]
    out = Core.MethodInstance[]
    Base.visit(Core.methodtable) do m
        m isa Method && any(r -> within(m.module, r), MODS) || return
        for mi in Base.specializations(m)
            mi isa Core.MethodInstance && isdefined(mi, :cache) && Base.isdispatchtuple(mi.specTypes) && mi.cache.owner === nothing && push!(out, mi)
        end
    end
    sort!(out; by = m -> string(m.specTypes)); shuffle!(Xoshiro(1), out)
    out[1:min(end, MAX)]
end
function infer(mis)      # into an empty cache; its code instances
    c = CC.ClosedCheck(TW === nothing ? nothing : TW._build_base(); package = false)
    world = Base.get_world_counter()
    if MODE == "check"
        mode = c.mode; act = CC.closed_active!(c)
        go(mi) = CC.typeinf_ext(CC.NativeInterpreter(world; inf_params = CC.InferenceParams(; force_enable_inference = true), closed = c), mi, CC.SOURCE_MODE_NOT_REQUIRED)
        try foreach(go, mis) finally CC.closed_active!(act) end
    else
        mode = CC.CompileMode(CC.SESSION; owner = c, record = :none)
        for mi in mis
            CC.typeinf_ext(CC.NativeInterpreter(world; facts = CC.mi_policy_facts(mi), mode), mi, CC.SOURCE_MODE_NOT_REQUIRED)
        end
    end
    r = copy(c.codes); CC.closed_drop!(c, world); r
end
function answer(ci)
    e = CC.decode_effects(ci.ipo_purity_bits)
    (ci.rettype, hasproperty(e, :nodyncall) ? e.nodyncall : true, hasproperty(e, :nortsite) ? e.nortsite : true)
end
key(ci) = (CC.get_ci_mi(ci), MODE == "session" && CC.ci_policy_facts(ci))
one(@nospecialize(x), n = 260) = first(replace(string(x), r"\s+" => " "), n)
function main()
    es = entries(); println("ENTRIES ", length(es), " ", SET, " ", MODE); infer(es[1:1])
    seen = Dict{Any,Dict{Any,Int}}(); ex = Dict{Any,Dict{Any,Any}}(); note(k, a) = (d = get!(Dict{Any,Int}, seen, k); d[a] = get(d, a, 0) + 1)
    for o in 0:NO-1
        t = @elapsed cs = infer(o == 0 ? es : shuffle(Xoshiro(o), es)); println("ORDER ", o, " ", length(cs), " codes, ", round(t; digits = 2), " s"); flush(stdout)
        for ci in cs; note(key(ci), answer(ci)); get!(get!(Dict{Any,Any}, ex, key(ci)), answer(ci), ci); end
    end
    ek = Set(es); al = Dict{Any,Any}()
    t = @elapsed for mi in first(es, parse(Int, get(ENV, "ALONE", "300"))); for ci in infer([mi]); CC.get_ci_mi(ci) === mi && (al[key(ci)] = answer(ci)); end; end
    println("ALONE ", length(al), " entries, ", round(t; digits = 2), " s")
    d = [k for (k, a) in seen if length(a) > 1]; dt = [k for k in d if length(unique(first.(keys(seen[k])))) > 1]
    println("TOTAL instances ", length(seen), " with more than one answer ", length(d), ", of these another type ", length(dt), "; entries ", length(es), " with more than one ", count(k -> k[1] in ek, d),
            ", another type ", count(k -> k[1] in ek, dt), "; entries not as alone in some order ", count(k -> haskey(seen, k) && any(!=(al[k]), keys(seen[k])), collect(keys(al))),
            "; entries with a call to dispatch alone ", count(a -> !a[2], values(al)))
    for k in sort!(d; by = k -> string(k[1].specTypes))
        println("DEP ", k[1] in ek ? "ENTRY " : "", k[1].def.module, ".", k[1].def.name, k[2] ? " facts" : "", "\t", one(k[1].specTypes), "\t", join([string(n, "x ", one(a, 200)) for (a, n) in seen[k]], " | "), haskey(al, k) ? "\talone " * one(al[k], 200) : "")
    end
    # where a difference starts: an instance with more than one answer none of whose callees has: its callees' answers in each of its codes
    ds = Set(k[1] for k in d); callees(ci) = Any[e isa Core.CodeInstance ? e : nothing for e in ci.edges if e isa Core.CodeInstance || e isa Core.MethodInstance]
    for k in d
        any(ci -> any(e -> (e isa Core.CodeInstance ? CC.get_ci_mi(e) : e) in ds && e !== k[1] && !(e isa Core.CodeInstance && CC.get_ci_mi(e) === k[1]), ci.edges), values(ex[k])) && continue
        println("START ", one(k[1].specTypes)); for (a, ci) in ex[k]
            println("   ", one(a), " ", CC.decode_effects(ci.ipo_purity_bits)); for e in ci.edges
                (e isa Core.CodeInstance || e isa Core.MethodInstance) && println("      ", e isa Core.CodeInstance ? one(answer(e), 80) : "no code named", "  ", one((e isa Core.CodeInstance ? CC.get_ci_mi(e) : e).specTypes, 150))
            end
        end
    end
end
main()
