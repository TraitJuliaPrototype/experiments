# ended.jl: which code of the port's images holds after its package's own load and is ended by a later load, what ended it and what question the
# ended code had recorded (README, "The first solve"). One fresh process, engine off, no code of the user's. The packages are loaded in
# the order TraitDifferentialEquations loads them. Printed after each load: `LOST`, an instance of the port's that the image brought and that did not hold at
# this very load; `ENDED`, one that held after an earlier load and ended at this one. Under each, every recorded membership question whose answer is
# not the recorded one now: with how many methods it was recorded, and how many there are. (An instance without one rests on another lost one.)
const T = Base.PkgId(Base.UUID("fc9886c1-0241-47c4-acfc-eaf7404dec9a"), "TraitDifferentialEquations")
import TraitWorld
const RU = Base.Compiler.ReinferUtils
one(s, n) = first(replace(string(s), r"\s+" => " ", "TraitWorld." => "", "TraitDifferentialEquations." => ""), n)
const PORT = Set([:TraitIndexing, :TraitArrayTools, :ODECore, :TraitRodas, :TraitNonlinearSolve, :TraitImplicit, :TraitNLSolvers, :TraitLinSolvers, :TraitDifferentialEquations])
owner(m) = nameof(Base.moduleroot(m.module))
# every code instance under the plain owner; those of an image of this port that are for the port's own methods or hold a port's type
function instances()
    out = Core.CodeInstance[]
    Base.visit(Core.methodtable) do m
        m isa Method || return
        for mi in Base.specializations(m)
            mi isa Core.MethodInstance && isdefined(mi, :cache) || continue
            c = mi.cache
            while true
                c.owner === nothing && push!(out, c)
                isdefined(c, :next) || break
                c = c.next
            end
        end
    end
    return out
end
holds(c) = c.max_world == typemax(UInt)
name(e) = e isa Core.CodeInstance ? "code of " * one(Base.Compiler.get_ci_mi(e).specTypes, 260) : e isa Core.MethodInstance ? "instance " * one(e.specTypes, 260) : e isa Method ? "method " * one(e.sig, 200) : one(e, 260)
absent(sig) = Base.Compiler.is_absence_sig(sig)
function show_one(word, c)
    m = Base.Compiler.get_ci_mi(c).def
    println("  ", word, " ", one(Base.Compiler.get_ci_mi(c).specTypes, 420), "\n      at ", owner(m), " ", basename(string(m.file)), ":", m.line, ", worlds ", c.min_world, " to ", c.max_world)
    isdefined(c, :edges) || return
    es = c.edges; j = 1
    while j <= length(es)
        e = es[j]
        if e isa Int
            if absent(es[j+1])
                now = Base._methods_by_ftype(es[j+1], -1, Base.get_world_counter())
                length(now) == abs(e) || println("      asked, recorded with ", e, " methods, now ", length(now), ": ", one(es[j+1], 300))
            end
            j += 2 + abs(e)
        else
            e isa Core.CodeInstance && !holds(e) && println("      rests on lost code of ", one(Base.Compiler.get_ci_mi(e).specTypes, 200))
            j += 1
        end
    end
end
function loads(names)
    seen = IdDict{Any,Nothing}()       # holds after an earlier load
    clog = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1); jlog = RU.debug_method_invalidation(true)
    for n in names
        n1, n2 = length(clog), length(jlog)
        Base.require(n)
        println("LOAD ", n.name, "  world ", Base.get_world_counter())
        Base.invokelatest(after, seen, n.name)
        println("  LOG of the running session (", length(clog) - n1, ")"); for x in clog[n1+1:end]; println("    | ", x isa Integer ? x : name(x)); end
        println("  LOG of the image's validation (", length(jlog) - n2, ")"); for x in first(jlog[n2+1:end], 400); println("    | ", x isa Vector ? one([name(y) for y in x], 300) : name(x)); end
    end
end
const known = IdDict{Any,Nothing}()
function after(seen, n)
    all = instances(); mine = filter(c -> owner(Base.Compiler.get_ci_mi(c).def) in PORT, all)
    dead = [c for c in keys(seen) if !holds(c)]
    lost = [c for c in mine if !holds(c) && !haskey(seen, c) && !haskey(known, c) && c.min_world > 1]
    key(c) = string(Base.Compiler.get_ci_mi(c).specTypes)
    println("  the port's own methods: ", count(holds, mine), " instances hold; lost at this load ", length(lost), "; of any package, ended by this load ", length(dead))
    foreach(c -> show_one("LOST", c), sort!(lost; by = key))
    foreach(c -> show_one("ENDED", c), sort!(dead; by = key))
    foreach(c -> delete!(seen, c), dead)
    for c in all; known[c] = nothing; holds(c) && (seen[c] = nothing); end
end
uuid(n) = Base.identify_package(T, n)
const ORDER = [uuid("ForwardDiff"), uuid("TraitIndexing"), uuid("TraitArrayTools"), uuid("ODECore"), uuid("TraitRodas"), uuid("TraitNonlinearSolve"), T]
loads(ORDER)
