# The methods that name a type variable a call may bind to a union, and what each rule makes of each variable.   Lines for count.py.
#     julia --project=<..> count.jl port <module> | comp <package> | programs <shard> <of>
#   V <module> <file:line> <method> <exported|internal> <variable> <its bound> <the bounds its structs state> <number|other> then for Ci S S* O O* C: open, or why it is one type
#     (S*, O*: the bound that only a struct states counts too, 1371; need: under S and O the author writes the annotation, under Ci nobody says so)
#   F <module> <file:line> <method> <kind> <the message> <the source line>       why Ci closes it
#   K <module> <methods asked> <refused as shipped> <seconds>
using TraitWorld
include("rules.jl"); const R = Rules; const B = R.B; const TW = TraitWorld
const KIND = ARGS[1]
one(s, n = 600) = first(replace(string(s), r"\s+" => " "), n)
const LINES = Dict{String,Vector{String}}()
line(f, l) = (v = get!(() -> isfile(f) ? readlines(f) : String[], LINES, f); 1 <= l <= length(v) ? strip(v[l]) : "")
at(f, l) = string(basename(string(f)), ":", l)
fname(m) = m.name === :kwcall && (u = Base.unwrap_unionall(m.sig).parameters; length(u) >= 3 && isdefined(u[3], :instance)) ? string(Base.unwrap_unionall(m.sig).parameters[3].instance) : string(m.name)
function report(name, M, stated, src = nothing)
    t0 = time()
    kinds = Dict(m => k for (m, k) in TW._package_methods(M) if k in (:public, :foreign, :internal))
    ms = Method[m for m in B.named_methods(M) if m.sig isa UnionAll]
    D0 = R.decide(R.RULES[:Ci], ms)
    asked = [m for m in ms if !isempty(R.variables(D0, m))]; ok = [m for m in asked if B.passes_alone(D0.U, m)]
    Ds = [D0; [R.decide(R.RULES[r], ok; stated, bystruct, share = D0, annotated = (m, v) -> false) for r in (:S, :O) for bystruct in (false, true)]; R.decide(R.RULES[:C], ok; share = D0)]
    for m in ok, (n, ub) in R.variables(D0, m)
        sb = (out = Any[]; R.stated_bounds(R.var_of(m, n), Base.unwrap_unionall(R.signature(m)), out); unique!(out))
        number = any(b -> R.istrait(b) && b <: Base.Additive, Any[ub; sb])
        println(join(("V", name, at(m.file, m.line), fname(m), kinds[m] === :internal ? "internal" : "exported", n, one(ub, 120), one(join(sb, " & "), 120), number ? "number" : "other",
                      (get(D.closed[m], n, :open) for D in Ds)...), '\t'))
    end
    for m in ok
        vs = Symbol[n for (n, _) in R.variables(D0, m)]; all(n -> R.is_open(D0, m, n), vs) && continue
        r = R.reading(D0, m, vs)
        for f in unique(f -> (f.kind, string(f.what)), r.faults); println(join(("F", name, at(m.file, m.line), fname(m), f.kind, one(f.what), src === nothing ? one(line(string(f.file), f.line), 200) : src), '\t')); end
        for n in R.unmet(D0, r); println(join(("F", name, at(m.file, m.line), fname(m), "calls", string(n.method.name, ", whose ", n.var, " needs one type"), src === nothing ? one(line(string(n.file), n.line), 200) : src), '\t')); end
    end
    println("K\t$name\t$(length(ok))\t$(length(asked) - length(ok))\t$(round(time() - t0, digits = 1))"); flush(stdout)
end
extra(names) = Any[getglobal(M, n) for M in Base.loaded_modules_array() for n in names if isdefined(M, n) && getglobal(M, n) isa Type && R.istrait(getglobal(M, n))]
if KIND == "port"
    @eval using TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations
    const NAME = Symbol(ARGS[2])
    M = NAME === :TableCore ? TraitTables.TableCore : NAME === :CSVCore ? TraitCSV.CSVCore : NAME in (:PlotCore, :Backend) ? getglobal(TraitMakie, NAME) : only(m for m in Base.loaded_modules_array() if nameof(m) === NAME)
    stated = Any[R.STATED; unique!(Any[extra((:CSVCell, :Interpolable)); Any[getglobal(X, :CSVCell) for X in (TraitCSV.CSVCore,) if isdefined(X, :CSVCell)]])]
    println("STATED\t", join(stated, ", "))
    Base.invokelatest(report, string(NAME), M, stated)
elseif KIND == "comp"
    Base.invokelatest(report, ARGS[2], Base.require(Main, Symbol(ARGS[2])), R.STATED)
else
    const SH, OF = parse(Int, ARGS[2]), parse(Int, ARGS[3])
    for (i, l) in enumerate(eachline(joinpath(@__DIR__, "..", "noread", "programs.txt")))
        i % OF == SH || continue
        t = unescape_string(l)
        for (w, pre, p) in (("any", "", t), ("Shape", "@trait Shape begin\n area(s::Shape)::Float64\nend\nexport Shape, area\n", replace(t, r"where \{T([,}])" => s"where {T<:Shape\1")))
            w == "Shape" && p == t && continue
            n = "$w$i"
            ok = try include_string(Main, "module $n\nusing TraitWorld, Random, Statistics, LinearAlgebra, Printf, Dates\n@enforce_fully_typed @trait_module\nexport f\n$pre$p\nend", "$n.jl"); true catch; false end
            ok || (println("X\t$n\t", l); continue)
            Base.invokelatest(report, n, getglobal(Main, Symbol(n)), R.STATED, l)
        end
    end
end
println("DONE")
