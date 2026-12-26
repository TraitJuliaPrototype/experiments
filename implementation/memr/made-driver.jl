# The build's driver with a proxy that only reports (part B, finding 1051): each place where the program's code makes an object at a type that is not known there, after the
# last round: `MADE <type> | how its type is computed | how many types it has by the members at the captured values' places | what it reaches | in`. Nothing of the build changes.
# `how`: `typeof` (each parameter is a constant or the type of a value), `other` (computed otherwise), `tuple`
const CC = Base.Compiler
Core.eval(CC, quote
const MADE = IdDict{Any,Any}()       # the `WideField` of the objects made => (how, their parameters' places)
end)
const SRC = read(joinpath(ENV["MEM_TREE"], "Compiler", "src", "forgotten.jl"), String)
let a = findfirst("function forgotten_made!(r::ForgottenReader", SRC)[1], s = SRC[a:findnext("\nend\n", SRC, a)[end]]
    p = "        for O in uniontypes(T), k in from:length(args)\n"; @assert count(p, s) == 1
    Core.eval(CC, Meta.parse(replace(s, p => "        made_note!(r, T, args, from)\n" * p)))
end
Core.eval(CC, quote
function made_param(r, @nospecialize(x), k::Int)
    c = argextype(x, r.ir)
    c isa Const && return c
    x isa SSAValue || return nothing
    s = r.ir[x][:stmt]
    isexpr(s, :call) && length(s.args) == 2 || return nothing
    f = singleton_type(argextype(s.args[1], r.ir))
    (f === typeof || f === Core._typeof_captured_variable) || return nothing
    P = ClosedSite(x.id => forgotten_key(r.result), k)
    forgotten_note!(r, FG_SITE, P, Any); forgotten_value!(r, s.args[2], P)
    return P
end
function made_note!(r, @nospecialize(T), args::Vector{Any}, from::Int)
    how = :other; ps = Any[]
    x = args[1]
    if singleton_type(argextype(x, r.ir)) === tuple
        how = :tuple
    elseif x isa SSAValue
        s = r.ir[x][:stmt]
        if isexpr(s, :call) && singleton_type(argextype(s.args[1], r.ir)) === Core.apply_type && argextype(s.args[2], r.ir) isa Const
            ps = Any[made_param(r, s.args[k], k) for k in 3:length(s.args)]
            how = any(p -> p === nothing, ps) ? :other : :typeof
        end
    end
    for O in uniontypes(T)
        isconcretetype(O) || (MADE[WideField(O, nothing, :made, forgotten_key(r.result))] = (how, ps, isexpr(x, :static_parameter) || (x isa SSAValue && isexpr(r.ir[x][:stmt], :static_parameter)) ? "static parameter" : x isa SSAValue ? r.ir[x][:stmt] : x, r.result.linfo))
    end
    return nothing
end
function closed_report_saturated()
    t = closed_tables()
    a = ClosedArrivals()
    out = IdDict{Any,Any}()       # the flows forward
    for (P, from) in t.flows, S in from; push!(get!(() -> Any[], out, S), P); end
    task = ClosedSite(Task, fieldindex(Task, :code, false))
    for (w, (how, ps, x, mi)) in MADE
        P = closed_objects_place(w)
        haskey(t.site_types, P) || !(P isa ClosedSite) || continue       # (a frame the program does not take)
        any(q -> (v = (q::Pair{Any,Any}).first; v.how === :made && v.object === w.object && v.at === w.at), t.wide) || continue
        n = 1
        for p in ps
            p isa ClosedSite || continue
            S = closed_arrivals!(a, p); k = 0
            for b in S; b == 0 ? (k += 1000) : iseven(b) ? (k += 1) : (k += 100); end
            n *= k
        end
        seen = IdSet{Any}(); work = Any[P]; reach = Any[]
        while !isempty(work)
            Q = pop!(work); Q in seen && continue; push!(seen, Q)
            (Q === task || Q isa Type && closed_typed_by_set(Q) && hasintersect(Q, w.object)) && push!(reach, Q === task ? :task : Q)
            append!(work, get(out, Q, ()))
        end
        Core.println(Core.stderr, "MADE ", w.object, " | ", how, " | ", how === :typeof ? n : -1, " | ", length(reach), reach isa Vector && !isempty(reach) ? reach : "", " | ", mi, " | ", x)
    end
end
end)
include(joinpath(ENV["MEM_TREE"], "test", "trimming", "juliac-buildscript.jl"))
unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())
