# Question 6, the second rule proposed: a pattern judged at its `@implement`, at a stand-in for each variable, by the library's own check of a member. (a) Over the patterns of the library, the ports and two of comp's packages
# as they stand: how many it would refuse, and why. (b) Over the wrong members of the stage's firstuse.jl: which faults it finds.      In a folder that holds work/*.csv:  julia --project=<work> q6_patterns.jl
using TraitWorld, TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations; import RingBuffers, SortedMaps, Uncertain, Numerics
const TW = TraitWorld
names_ = Base.IdSet{Core.TypeName}(); seen = Base.IdSet{Module}()
function walk(m::Module)
    m in seen && return; push!(seen, m)
    for n in names(m; all = true); isdefined(m, n) || continue; v = try getglobal(m, n) catch; continue end
        v isa Module && parentmodule(v) === m && v !== m && walk(v); v isa Type && (u = Base.unwrap_unionall(v)) isa DataType && push!(names_, u.name); end
end
foreach(walk, [Core; Base; collect(values(Base.loaded_modules))])
function judge(pat, X)
    S = try TW._open_type(pat) catch e; return (:nostand, String[first(sprint(showerror, e), 120)]) end
    (S isa DataType && isconcretetype(S)) || return (:nostand, String[string(S)])
    r = TW._member_instance_at(S, X); r === nothing && return (:noinstance, String[string(S)])
    ps = try TW.check_member(TW.bare(X), S; stated = r.inst, how = r.how)[3] catch e; String["the check raises: " * first(sprint(showerror, e), 200)] end
    return (isempty(ps) ? :passes : :refused, ps)
end
function patterns(nms)
    out = Any[]
    for n in nms, en in getfield(n, :memberships, :acquire)
        getfield(en, :max_world, :acquire) == typemax(UInt64) || continue; pat = getfield(en, :member); TW._is_pattern(pat) || continue
        core = Base.unwrap_unionall(pat); core isa DataType && (core.name === Base.unwrap_unionall(TW.Dynamic).name || core.name === Base.unwrap_unionall(TW.Compiled).name || TW.istrait(core)) && continue
        push!(out, (pat, getfield(en, :set).wrapper)); end
    return out
end
count_ = Dict{Any,Int}(); bump(k) = count_[k] = get(count_, k, 0) + 1; lines = String[]; why = Dict{String,Int}()
kind(p) = occursin("no method serves", p) ? "no method at the stand-in" : occursin("infers its result", p) ? "a result never within" : occursin("field", p) ? "a field" : occursin("equation", p) ? "an equation" : occursin("concrete", p) ? "concreteness" : occursin("the check raises", p) ? "the check itself raises" : occursin("iterstate", p) ? "iterstate" : occursin("IteratorSize", p) ? "IteratorSize" : "other"
for (pat, X) in patterns(names_)
    TW.contract(X) === nothing && (bump("a set without a contract of the library's"); continue)
    u = Base.unwrap_unionall(pat); (isabstracttype(u) || u.name === Tuple.name || u.name === Type.body.name) && (bump("an abstract type, a tuple, a type: $(isabstracttype(u) ? "abstract" : u.name.name)"); continue)
    k, ps = judge(pat, X)
    bump(k); k === :refused && (push!(lines, string(pat, " in ", X, ": ", join(first.(ps, 220), " / "))); foreach(w -> why[w] = get(why, w, 0) + 1, unique(kind.(ps))))
end
println("(a) patterns in the packages as they stand:"); for (k, v) in sort!(collect(count_); by = last, rev = true); println("  ", v, "  ", k); end
println("    refused, by reason: ", why); foreach(l -> println("    ", first(l, 420)), lines)
println("(b) the wrong members of firstuse.jl, at the stand-in:")
src = read(joinpath(ENV["STAGE"], "probe", "firstuse.jl"), String); i = findfirst("const CASES = [", src)[1]; j = findnext("\n]\n", src, i)[end]; include_string(Main, src[i:j])
for (k, (name, (decl, use))) in enumerate(CASES)
    M = Module(Symbol(:C, k)); Core.eval(M, :(using TraitWorld))
    r = try include_string(M, decl); nothing catch e; "refused at the declaration today" end
    r === nothing || (println("  ", rpad(name, 64), r); continue)
    nms = [Base.unwrap_unionall(getglobal(M, n)).name for n in names(M; all = true) if isdefined(M, n) && getglobal(M, n) isa Type && parentmodule(getglobal(M, n)) === M]
    ps = Base.invokelatest(() -> [judge(p, X) for (p, X) in patterns(nms)])
    println("  ", rpad(name, 64), isempty(ps) ? "no pattern" : join([string(k, " ", first(join(p, " / "), 200)) for (k, p) in ps], "; "))
end
