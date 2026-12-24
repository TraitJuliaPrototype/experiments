# report.jl <own modules, by comma> <package or script>… : part 4's rule as a report over right programs. Loads the packages, runs the
# scripts in Main, and asks at every instance the run compiled of the own modules' methods (concrete types) what calls can only raise.
using TraitWorld
const T = TraitWorld
const OWN = split(ARGS[1], ',')
_path(p) = isabspath(p) ? p : joinpath(ENV["R"], p)
for a in ARGS[2:end]
    if endswith(a, ".jl")
        try redirect_stdout(() -> Base.include(ex -> ex == :(summary()) ? nothing : ex, Main, _path(a)), devnull) catch e; println("SCRIPT\t", a, "\t", first(sprint(showerror, e), 600)) end
    else
        Core.eval(Main, :(using $(Symbol(a))))
    end
end
inside(m::Module) = (while true; string(nameof(m)) in OWN && return true; (m === Base || m === Core || Base.is_root_module(m)) && return false; p = parentmodule(m); p === m && return false; m = p; end; false)
const sigs = Any[]
Base.visit(Core.methodtable) do m
    m isa Method && inside(m.module) || return
    for mi in Base.specializations(m)
        mi isa Core.MethodInstance && isdefined(mi, :cache) && Base.isdispatchtuple(mi.specTypes) && push!(sigs, mi.specTypes)
    end
end
isdefined(Main, :main) && "Main" in OWN && push!(sigs, Tuple{typeof(Main.main),Vector{String}})
unique!(sort!(sigs; by = string))
one(s, n) = first(replace(string(s), r"\s+" => " "), n)
const hits, failed = Dict{Any,Int}(), Ref(0)
const t0 = time()
for s in sigs
    time() - t0 > parse(Float64, get(ENV, "FOR", "900")) && (println("STOPPED after ", findfirst(==(s), sigs), " of ", length(sigs)); break)
    r = try T.fully_typed_by_type(s) catch e; failed[] += 1; println("FAILED\t", one(s, 200), "\t", one(sprint(showerror, e), 200)); continue end
    for x in r.raising
        k = (x.file, x.line, x.call, x.raises)
        get!(hits, k, 0) == 0 && println("HIT\t", basename(string(x.file)), ":", x.line, "\t", one(x.call, 160), "\traises ", one(x.raises, 160), "\tin ", one(x.code.specTypes, 200), "\t", join(x.cause, " > "))
        hits[k] += 1
    end
end
println("REPORT\t", ARGS[1], "\t", join(basename.(ARGS[2:end]), " "), "\tinstances ", length(sigs), "\tplaces hit ", length(hits), "\tnot checked ", failed[], "\t", round(time() - t0; digits = 1), " s")
