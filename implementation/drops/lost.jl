# lost.jl <package,...>: the code of package images that no world runs, each with its cause. The packages are loaded in the order given; after each package's own load
# (its dependencies one by one) every code instance is read. Printed, tab-separated:
#   LOST  <package whose load it is>  <module of the method>  <the instance>  <cause>      code the image brought that does not hold right after this load
#   DEAD  code that had ended already when the image was written (worlds 1 to 0 in the image) and has no live version beside it: no loss of this load, no cause given
#   ENDED the same, for code that held after an earlier load
#   WIDE  <set>  <in code that holds>  <in code that does not>  <with members listed>      records of "every membership of the set" in the images' code; RECORDS: the sums
#   LOAD  <package>  <instances that hold>  <lost>  <ended>  <dead>
# The cause is found by asking each recorded question again: `every membership of X` (a wide record), `X of S` (a pair that is met now), `call <sig>: +<method>` (a call that finds
# other methods), `rests on <instance>` (its callee is lost), `binding`, `invoke`, `?`.
const C = Base.Compiler; const RU = C.ReinferUtils; const ORDER = split(ARGS[1], ",")
one(s, n = 230) = first(replace(string(s), r"\s+" => " ", r"\b(TraitWorld|TraitDifferentialEquations|TraitArrayTools|ODECore)\." => ""), n)
spec(c) = C.get_ci_mi(c).specTypes
holds(c) = c.max_world == typemax(UInt)
pair(sig) = (p = Base.unwrap_unionall(sig).parameters; (p[2].parameters[1], p[3].parameters[1]))
setname(sig) = (x = pair(sig)[1]; one(x isa TypeVar ? x.ub : x, 60))
wide(sig) = (s = pair(sig)[2]; s isa TypeVar && s.ub === Any)
member(sig) = (s = pair(sig)[2]; one(s isa TypeVar ? "<:" * string(s.ub) : s, 120))
# the methods a recorded lookup finds now that it did not record, and those it no longer finds
const KEPT = applicable(RU.verify_invokesig, Any, first(methods(sin)), UInt(0), Any[], nothing)      # (since stage keep: a check's kept code, owned by the build's table)
kept(c) = c.owner isa Core.MethodTable ? c.owner : nothing; more(c) = KEPT ? (kept(c),) : ()
function changed(sig, es, i, n, k = nothing)
    now = k === nothing || C.is_absence_sig(sig) ? Base._methods_by_ftype(sig, -1, Base.get_world_counter()) : C.findall(sig, C.BuildMethodTable(Base.get_world_counter(), k)); now === nothing && return "?"
    now isa C.MethodLookupResult && (now = now.matches)
    old = Any[RU.get_method_from_edge(es[i+j-1]) for j in 1:n]; ms = Any[m.method for m in now]
    if C.is_absence_sig(sig); ms = Any[m.method for m in now if ccall(:jl_absence_met_at_bottom, Cint, (Any,), m.spec_types) == 0]; end
    new = setdiff(ms, old); gone = setdiff(old, ms)
    isempty(new) && isempty(gone) && return nothing
    join([["+" * one(m.sig, 110) * " of " * string(parentmodule(m)) for m in first(new, 2)]; ["-" * one(m.sig, 110) for m in first(gone, 2)]], " ") * (length(new) > 2 ? " and $(length(new)-2) more" : "")
end
# what the image's validation said of an instance (Julia's own log): the callee or the edge that lost it
const LOG = RU.debug_method_invalidation(true); const WHY = IdDict{Any,Any}(); const ENDEDBY = IdDict{Any,String}(); const LOGGED = Ref(0)
function readlog()
    i = LOGGED[] + 1
    while i <= length(LOG)
        if i + 1 <= length(LOG) && LOG[i+1] == "verify_methods" && LOG[i] isa Core.CodeInstance; i + 2 <= length(LOG) && get!(WHY, LOG[i], LOG[i+2]); i += 3
        elseif i + 2 <= length(LOG) && LOG[i+1] == "insert_backedges_callee"; WHY[LOG[i+2]] = LOG[i]; i += 4
        else i += 1; end
    end
    LOGGED[] = length(LOG)
end
# Where no recorded question is answered differently: Julia ends a caller also by a new method that meets a call of which the edges hold no list (`T, methodtable`: too many methods, or
# not all of the call covered), or that takes part of a call beside the methods found. `met(c)`: the first such pair; `[concrete]` where the call's types are all concrete.
const SINCE = Ref(Base.get_world_counter()); const NEW = Method[]
function newmethods!(w0); empty!(NEW); Base.visit(m -> (m isa Method && m.primary_world > w0 && push!(NEW, m); nothing), Core.methodtable); end
conc(@nospecialize T) = Base.isdispatchtuple(T) ? " [concrete]" : ""
function met(c)
    es = c.edges; got = nothing
    for j in 1:length(es)
        e = es[j]; T = e isa Type && j < length(es) && es[j+1] isa Core.MethodTable ? e : e isa Int && !C.is_absence_sig(es[j+1]) ? es[j+1] : e isa Union{Core.CodeInstance,Core.MethodInstance} ? mi_of(e).specTypes : nothing
        T isa Type || continue; open = e isa Type
        for m in NEW
            C.is_absence_sig(m.sig) && continue
            typeintersect(T, m.sig) === Union{} && continue
            x = string(open ? "a call without a list" : "a call", conc(T), " meets a new method: ", one(T, 160), " <- ", one(m.sig, 110), " of ", parentmodule(m))
            open && return x; got === nothing && (got = x)
        end
    end
    got
end
mi_of(x) = x isa Core.CodeInstance ? C.get_ci_mi(x) : x
# the code of an edge that has ended: the edge's own, or, where it names an instance only, that instance's
gone(@nospecialize x) = x isa Core.CodeInstance ? (holds(x) ? nothing : x) : x isa Core.MethodInstance && isdefined(x, :cache) ? (v = versions(x.cache); any(holds, v) ? nothing : v[1]) : nothing
function cause(c, seen = IdSet{Any}())
    isdefined(c, :edges) || return "no record"; push!(seen, c)
    es = c.edges; j = 1; rest = nothing; more_ = Any[]; also(@nospecialize x) = (g = gone(x); g === nothing || (rest === nothing ? (rest = g) : push!(more_, g)); nothing)
    while j <= length(es)
        e = es[j]
        if e isa Int
            n = abs(e); s = es[j+1]; d = changed(s, es, j + 2, n, kept(c))
            if d !== nothing
                C.is_absence_sig(s) && return wide(s) ? "every membership of " * setname(s) * (n == 0 ? "" : ": " * d) : "a membership of $(setname(s)) at $(member(s)): " * d
                return "call " * one(s, 160) * conc(s) * ": " * d
            end
            foreach(also, es[j+2:j+1+n])      # (a callee listed with its call)
            j += 2 + n
        elseif e isa Union{Core.CodeInstance,Core.MethodInstance}
            RU.verify_call(mi_of(e).specTypes, es, j, 1, Base.get_world_counter(), true, Any[], more(c)...)[2] == 0 && return "call " * one(mi_of(e).specTypes, 160) * conc(mi_of(e).specTypes) * ": another method"
            also(e); j += 1
        elseif e isa Core.Binding; RU.binding_was_invalidated(e) && return "binding " * string(e.globalref); j += 1
        elseif e isa Method; j += 1
        else
            x = es[j+1]
            if !(x isa Core.MethodTable) && e isa Type
                m = x isa Method ? x : mi_of(x).def; w = RU.verify_invokesig(e, m, Base.get_world_counter(), Any[], more(c)...)
                w[2] == 0 && return "invoke " * one(e, 160)
                also(x)
            end
            j += 2
        end
    end
    m = C.get_ci_mi(c).def; m isa Method && (m.did_scan_source & 0x4) != 0 && return "a binding of its source"
    rest === nothing && (rest = get(WHY, c, nothing))
    rest === c && (rest = nothing)
    rest === nothing && return (x = met(c); x === nothing ? "?" : x)
    # of the callees that have ended, the first whose own cause has a name (a cycle: the callees beside it)
    if rest isa Core.CodeInstance; for g in more_
        k = rest in seen ? "" : through(rest, seen); (k == "" || endswith(k, "?") || occursin("rests on code that rests on it", k)) || return k
        rest = g; end; end
    rest isa Core.CodeInstance || return "at the load: " * one(rest)
    return rest in seen ? "rests on code that rests on it" : through(rest, seen)
end
through(rest, seen) = haskey(ENDEDBY, rest) ? string("rests on ", one(spec(rest), 110), " <- ended by the load of ", ENDEDBY[rest], ": ", cause(rest, seen)) :
    string("rests on ", one(spec(rest), 110), " <- ", replace(cause(rest, seen), r"^rests on .* <- " => ""))
versions(c) = (o = Any[]; x = C.get_ci_mi(c).cache; while true; push!(o, x); isdefined(x, :next) || return o; x = x.next; end)
function instances()
    out = Core.CodeInstance[]
    Base.visit(Core.methodtable) do m
        m isa Method || return
        for mi in Base.specializations(m)
            mi isa Core.MethodInstance && isdefined(mi, :cache) || continue
            c = mi.cache
            while true; push!(out, c); isdefined(c, :next) || break; c = c.next; end
        end
    end
    out
end
inimage(c) = ccall(:jl_object_in_image, UInt8, (Any,), c) != 0        # (what this process infers itself is no image's code)
const known = IdDict{Any,Bool}(); const images = Core.CodeInstance[]; const BEFORE = IdSet{Any}(); first_scan = Ref(true)
function after(id)
    readlog(); newmethods!(SINCE[]); SINCE[] = Base.get_world_counter(); all = instances(); lost = Any[]; ended = Any[]; dead = Any[]
    for c in all
        inimage(c) || continue
        h = holds(c)
        if !haskey(known, c)
            first_scan[] || (h ? push!(images, c) : c.min_world == 1 ? push!(dead, c) : push!(lost, c))
        elseif known[c] && !h; push!(ended, c); id === nothing || (ENDEDBY[c] = id.name); end
        known[c] = h
    end
    first_scan[] && foreach(c -> push!(BEFORE, c), all); first_scan[] = false; id === nothing && return
    for (w, cs) in ("LOST" => lost, "ENDED" => ended), (s, c) in sort!([(one(spec(c)), c) for c in cs]; by = first)
        println(w, "\t", id.name, "\t", nameof(Base.moduleroot(C.get_ci_mi(c).def.module)), "\t", s, "\t", c.owner === nothing ? "" : "[" * one(c.owner, 40) * "] ", cause(c))
    end
    for c in dead; any(holds, versions(c)) || println("DEAD\t", id.name, "\t", nameof(Base.moduleroot(C.get_ci_mi(c).def.module)), "\t", one(spec(c)), "\t"); end
    println("LOAD\t", id.name, "\t", count(holds, images), "\t", length(lost), "\t", length(ended), "\t", length(dead)); flush(stdout)
end
after(nothing)
# every package of the environment's manifest that the asked ones need, its dependencies first
import TOML
const MAN = TOML.parsefile(joinpath(dirname(Base.active_project()), "Manifest.toml"))["deps"]
function need!(out, n)
    n in out && return
    haskey(MAN, n) || return
    ds = get(MAN[n][1], "deps", String[]); for d in (ds isa Dict ? keys(ds) : ds); need!(out, d); end
    n in out || push!(out, n)
end
const LOADS = String[]; foreach(n -> need!(LOADS, String(n)), ORDER)
for n in LOADS; id = Base.PkgId(Base.UUID(MAN[n][1]["uuid"]), n); haskey(Base.loaded_modules, id) && continue; Base.require(id); Base.invokelatest(after, id); end
# the records the images hold: [set] => (in code that holds, in code that does not, of these with members at the time); and all records that name a pair
let sets = Dict{String,Vector{Int}}(), np = 0, nc = 0
    for c in keys(known)
        inimage(c) && c.min_world != 1 && isdefined(c, :edges) && !(c in BEFORE) || continue
        w = false
        for j in 1:length(c.edges)-1
            c.edges[j] isa Int && C.is_absence_sig(c.edges[j+1]) || continue
            wide(c.edges[j+1]) || (np += 1; continue)
            v = get!(sets, setname(c.edges[j+1]), [0, 0, 0]); v[holds(c) ? 1 : 2] += 1; v[3] += c.edges[j] != 0; w = true
        end
        nc += w
    end
    for (k, v) in sort!(collect(sets); by = x -> -sum(x[2][1:2])); println("WIDE\t", k, "\t", v[1], "\t", v[2], "\t", v[3]); end
    println("RECORDS\tnaming a pair ", np, "\tevery membership of a set ", sum(x -> x[1] + x[2], values(sets); init = 0), " in ", nc, " instances")
end
