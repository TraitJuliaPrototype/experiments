# E-936: one row, one version (bad: as written; good: repaired), one catcher's side (engine: the bounds check; other: the closed checks and the program).
#     julia rowrun.jl <row id or file> <bad|good> <engine|other>      prints lines `R\t…`, read by table.py
using TraitWorld
const TW = TraitWorld
const CC = Base.Compiler
include("rows.jl")
const KEY, VER, ARM = ARGS     # (ARM: engine, other, members, recheck)
row = only(r for r in ROWS if (haskey(r, :file) ? r.file : r.id) == KEY)
const ID = haskey(row, :file) ? row.file : row.id
crow = haskey(row, :file) ? Base.include(Module(), joinpath(@__DIR__, "../must-refuse/rows", row.file * ".jl")) : nothing
pkg = crow === nothing ? row.pkg : crow.package
after = crow !== nothing && haskey(crow, :after) ? crow.after : ""
prog = haskey(row, :main) ? "module ArchProg\nusing TraitWorld\nimport $(join(["..$(m.captures[1])" for m in eachmatch(r"^module (\w+)"m, pkg * after)], ", "))\nmain(args::Vector{String}) = $(row.main)\nend\n" : crow.program
endnl(s) = isempty(s) || endswith(s, "\n") ? s : s * "\n"
full = string(endnl(pkg), "#AFTER\n", endnl(after), "#PROGRAM\n", endnl(prog))
for x in row.ok; occursin(x, full) || error("row $ID: `ok` not found: $x"); end
bad = full
if VER == "good"
    for (a, b) in row.fix
        occursin(a, full) || error("row $ID: `fix` not found: $a")
        global full = replace(full, a => b)
    end
end
full = replace(full, "@enforce_fully_typed" => "@warn_not_fully_typed")
lines = split(full, '\n')
# the sections: each top-level module of the package, then the later edit, then the program
struct Part; name::String; from::Int; to::Int; end
parts = Part[]
ia = findfirst(==("#AFTER"), lines); ip = findfirst(==("#PROGRAM"), lines)
let src = join(lines[1:ia-1], "\n"), pos = 1
    while true
        while pos <= ncodeunits(src) && isspace(src[pos]); pos = nextind(src, pos); end
        pos > ncodeunits(src) && break
        from = count(==('\n'), SubString(src, 1, pos)) + 1
        (e, next) = Meta.parse(src, pos)
        to = count(==('\n'), rstrip(SubString(src, 1, prevind(src, next)))) + 1
        e === nothing || (Meta.isexpr(e, :module) ? push!(parts, Part(string(e.args[2]), from, to)) : error("row $ID: line $from outside a module"))
        pos = next
    end
end
ip > ia + 1 && push!(parts, Part("AFTER", ia + 1, ip - 1))
push!(parts, Part("PROGRAM", ip + 1, length(lines)))
part_of(l) = (i = findfirst(p -> p.from <= l <= p.to, parts); i === nothing ? "-" : parts[i].name)
const FILE = "row_$ID.jl"
inner(e) = (while e isa LoadError; e = e.error; end; e)
one(s, n = 400) = first(replace(string(s), r"\s+" => " "), n)
out(kind, receiver, origin, inst, line, msg) = println(join(("R", ID, VER, ARM, receiver, kind, origin, one(inst, 160), line, line isa Int && line > 0 ? part_of(line) : "-",
    line isa Int && 0 < line <= length(lines) ? one(strip(lines[line]), 160) : "-", one(msg)), "\t"))
line_in(file, line) = string(file) == FILE ? Int(line) : 0
evalpart(p) = include_string(Main, "\n"^(p.from - 1) * join(lines[p.from:p.to], "\n") * "\n", FILE)
mod_of(p) = (isdefined(Main, Symbol(p.name)) ? getglobal(Main, Symbol(p.name)) : nothing)
text(p) = join(lines[p.from:p.to], "\n")
checked(p) = occursin("@warn_not_fully_typed", text(p))
depends(p, q) = occursin(Regex("\\b$(q.name)\\b"), text(p))

# ---- the engine
seen_engine = Set{Any}()
function engine!(p, receiver)
    M = mod_of(p); M isa Module || return
    r = Base.invokelatest(check_bounds, M)
    for v in r.verdicts, f in v.faults
        k = (p.name, v.method.name, f.kind, string(f.what), f.line)
        k in seen_engine && continue
        push!(seen_engine, k)
        out("fault:$(f.kind)", receiver, "standin", v.method.name, line_in(f.file, f.line), f.what)
    end
    out("verdicts", receiver, "standin", p.name, 0, join([string(v.method.name, "=", v.verdict) for v in r.verdicts], " "))
end
# ---- what a declaration says by itself, in a module of no mode
seen_declared = Set{Any}()
function declared!(p)
    M = mod_of(p); (M isa Module && !checked(p)) || return
    rep = try Base.invokelatest(check_declared, M) catch e; return out("harness", p.name, "declaration", "", 0, sprint(showerror, e)) end
    for f in rep.faults
        s = one(f)
        s in seen_declared && continue; push!(seen_declared, s)
        l = try line_in(f.method.file, f.method.line) catch; m = match(Regex("$(FILE):(\\d+)"), sprint(show, f)); m === nothing ? 0 : parse(Int, m.captures[1]) end
        out("declaration", p.name, "declaration", "", l, sprint(show, f))
    end
end

# ---- the alternative: the instances of an entry
const SCALARS = Any[Int, Float64, String, Symbol, Nothing, Vector{Float64}, Tuple{Int,Int}, typeof(abs), typeof(string)]
istrait_(T) = try TW._istrait_type(T) catch; false end
exported_structs(M) = Any[T for n in names(M) if isdefined(M, n) for T in (getglobal(M, n),) if T isa DataType && isconcretetype(T) && parentmodule(T) === M && !(T <: Function)]
function subs(S)       # the concrete subtypes a package of the row declares under its own abstract type
    r = Any[]
    for p in parts
        M = mod_of(p); M isa Module || continue
        for n in names(M; all = true)
            (isdefined(M, n) && !startswith(string(n), "#")) || continue
            T = getglobal(M, n)
            T isa DataType && isconcretetype(T) && T <: S && parentmodule(T) === M && push!(r, T)
        end
    end
    unique(r)
end
is_rows(m) = any(p -> mod_of(p) === m, parts)
home(T) = (u = Base.unwrap_unionall(T); u isa DataType ? parentmodule(u) : Base)
# (type, origin) candidates of a variable or an argument bounded by B
function cands(B, M; container = false)
    B === Any && return Any[(T, "battery") for T in vcat(SCALARS, container ? Any[Union{Missing,Float64}] : Any[], exported_structs(M))]
    B isa Union && return unique(reduce(vcat, Any[cands(t, M; container) for t in Base.uniontypes(B)]))
    if istrait_(B)
        r = Any[]
        X = B
        Xs = X isa UnionAll ? Any[try X{T} catch; nothing end for T in (Int, Float64, String)] : Any[X]
        for X1 in Xs
            (X1 === nothing || Base.has_free_typevars(X1)) && continue
            u = Base.unwrap_unionall(X1)
            if u isa DataType && u.name.name === :Callable
                push!(r, (Dynamic{X1}, "strict")); continue
            end
            for T in TW.members_of(X1)
                T1s = T isa UnionAll ? Any[try T{S} catch; nothing end for S in (Int, Float64, String)] : Any[T]
                for T1 in T1s
                    T1 isa DataType && isconcretetype(T1) && !(T1 <: Dynamic) && !(T1 <: Compiled) && T1 <: X1 || continue
                    push!(r, (T1, string("strict@", is_rows(home(T1)) ? nameof(home(T1)) : "-")))
                end
            end
            try D = Dynamic{X1}; push!(r, (D, "strict")) catch end
        end
        return unique(r)
    end
    if B isa Type && isabstracttype(Base.unwrap_unionall(B)) || (B isa UnionAll)
        own = is_rows(home(B))
        r = Any[(T, string("strict@", nameof(home(T)))) for T in subs(B)]
        own || append!(r, Any[(T, "battery") for T in Any[Int, Float64, Rational{Int}, String, SubString{String}, Vector{Float64}, UnitRange{Int}, IOBuffer] if T <: B])
        return unique(r)
    end
    return Any[(B, "strict")]
end
worse(a, b) = a == "battery" || b == "battery" ? "battery" : a == "strict" ? b : a
incontainer(b, v) = any(p -> p !== v && !(p isa DataType && p <: Type) && Base.has_free_typevars(p) , b.parameters)
function instances(sig, M)
    vars = TypeVar[]; s = sig
    while s isa UnionAll; push!(vars, s.var); s = s.body; end
    F = s.parameters[1]
    choices = Vector{Any}[]
    for v in vars
        if v.ub isa Type && !Base.has_free_typevars(v.ub)
            iscount = any(p -> p isa Core.TypeofVararg && isdefined(p, :N) && p.N === v || (p isa DataType && p <: Tuple && any(q -> q isa Core.TypeofVararg && isdefined(q, :N) && q.N === v, p.parameters)), s.parameters)
            push!(choices, iscount ? Any[(k, "battery") for k in 0:3] : cands(v.ub, M; container = incontainer(s, v)))
        else
            push!(choices, cands(Any, M))
        end
    end
    combos = Vector{Any}[]
    if length(vars) <= 1
        combos = isempty(vars) ? [Any[]] : [Any[c] for c in choices[1]]
    else
        for c in choices[1]      # all variables at the same type where each takes it
            t = Any[c]
            for k in 2:length(vars); i = findfirst(x -> x[1] == c[1], choices[k]); i === nothing ? break : push!(t, choices[k][i]); end
            length(t) == length(vars) && push!(combos, t)
        end
        for ts in ((Int, Float64), (String, Int))
            t = Any[]
            for k in 1:length(vars); i = findfirst(x -> x[1] == ts[mod1(k, 2)], choices[k]); i === nothing ? break : push!(t, choices[k][i]); end
            length(t) == length(vars) && push!(combos, t)
        end
        isempty(combos) && (combos = [Any[x...] for x in Iterators.take(Iterators.product(choices...), 40)])
    end
    r = Any[]
    for c in combos
        S = sig; org = "strict"; ok = true
        for (T, o) in c
            S = try S{T} catch; ok = false; break end
            org = worse(org, o)
        end
        ok && S isa DataType || continue
        args = Vector{Any}[]
        for p in S.parameters[2:end]
            if p isa Core.TypeofVararg
                T = isdefined(p, :T) ? p.T : Any
                push!(args, Any[(:va, T)])
            elseif p isa DataType && p <: Tuple && any(q -> q isa Core.TypeofVararg, p.parameters)
                push!(args, Any[(Tuple{p.parameters[1:length(p.parameters)-1]..., fill(p.parameters[end].T, k)...}, "battery") for k in 0:3])
            elseif p isa DataType && isconcretetype(p) || p isa DataType && p <: Type
                push!(args, Any[(p, "strict")])
            else
                push!(args, cands(p, M))
            end
        end
        n = length(args)
        va = n > 0 && length(args[end]) == 1 && args[end][1][1] === :va
        fixed = va ? args[1:end-1] : args
        for xs in Iterators.take(Iterators.product(fixed...), 60)
            o = org; for x in xs; o = worse(o, x[2]); end
            ts = Any[x[1] for x in xs]
            if va
                T = args[end][1][2]; T = T === Any || !(T isa DataType && isconcretetype(T)) ? Int : T
                for k in 0:3; push!(r, (Tuple{F, ts..., fill(T, k)...}, "battery")); end
            else
                push!(r, (Tuple{F, ts...}, o))
            end
        end
    end
    return unique(r)
end
function entries(M)
    es = Any[m for m in TW.package_entries(M; own = true)]
    for (m, _) in TW._package_methods(M)
        (isdefined(m, :ccallable) || m.name === :__init__) && !(m in es) && push!(es, m)
    end
    for m in copy(es)       # a keyword method's body, at its keywords' declared types
        ks = try Base.kwarg_decl(m) catch; Symbol[] end
        isempty(ks) && continue
        b = try Base.bodyfunction(m) catch; nothing end
        b === nothing || for x in methods(b); x in es || push!(es, x); end
    end
    return unique(es)
end
function refusals(sig)
    ms = Base._methods_by_ftype(sig, 2, Base.get_world_counter())
    ms isa Vector && length(ms) == 1 || return Any[("nomethod", 0, "no one method at the instance")]
    r = Base.invokelatest(TW.fully_typed_by_type, sig)
    o = Any[]
    for s in r.nomethods; push!(o, ("nomethod", line_in(s.file, s.line), string(s.call, " | ", join(first(s.cause, 2), " < ")))); end
    for s in r.nomethods_reported; push!(o, ("nomethod", line_in(s.file, s.line), string(s.call, " | ", join(first(s.cause, 2), " < ")))); end
    for s in r.sites; push!(o, ("dispatch:$(s.kind)", line_in(s.file, s.line), string(s.call, " | ", join(first(s.cause, 2), " < ")))); end
    m = ms[1].method
    d = try CC.declared_function_result(Base.unwrap_unionall(sig).parameters[1], sig) catch; nothing end
    d === nothing || r.result === nothing || r.result <: d || push!(o, ("result", line_in(m.file, m.line), string("returns ", r.result, ", declared ", d)))
    for s in r.nomethods_elsewhere; push!(o, ("elsewhere", 0, string(s.owner, ": ", s.call))); end
    return o
end
# Added after the first run (README, "added later"): the engine's own reading, at an instance in place of the stand-ins.
const SIGS = Base.IdDict{Any,Any}(); const MEMBERS = Ref(false)
if ARM == "members"
    src = read(joinpath(ENV["LIB"], "src/bounds.jl"), String)
    a = findfirst("\nfunction check_signatures_of(m::Method)", src); b = findnext("\nend\n", src, last(a))
    Core.eval(TW.Bounds, Meta.parse(replace(src[first(a)+1:last(b)], "check_signatures_of" => "_check_signatures_of0")))
    Core.eval(TW.Bounds, :(check_signatures_of(m::Method) = $MEMBERS[] ? get($SIGS, m, TW.CheckSignature[]) : _check_signatures_of0(m)))
end
function member_refusals(M, m, sig)
    empty!(SIGS); SIGS[m] = TW.CheckSignature[TW.CheckSignature(m, sig, TW.StandInVar[], String[])]
    MEMBERS[] = true
    es = Base.invokelatest(TW.Bounds.bounds_entries, M); m in es || push!(es, m)
    r = try Base.invokelatest(check_bounds, M; ms = es) finally MEMBERS[] = false end
    return Any[("fault:$(f.kind)", line_in(f.file, f.line), string(f.what)) for v in r.verdicts for f in v.faults]
end
asked = Dict{String,Int}()
done_inst = Set{Any}()
function alternative!(upto; receiver_all = nothing)
    for p in parts[1:upto]
        checked(p) || continue
        M = mod_of(p); M isa Module || continue
        for m in entries(M), (sig, org) in (try instances(m.sig, M) catch e; out("harness", p.name, "strict", m.name, 0, sprint(showerror, e)); Any[] end)
            o, u = occursin('@', org) ? split(org, '@') : (org, "-")
            receiver = p.name
            if u != "-" && u != p.name
                q = parts[findfirst(x -> x.name == u, parts)]
                receiver = depends(q, p) ? q.name : depends(p, q) ? p.name : "nobody"
            end
            receiver == "nobody" && continue
            receiver_all === nothing || (receiver = receiver_all)
            (receiver, sig) in done_inst && continue
            push!(done_inst, (receiver, sig))
            asked[string(receiver, " ", o)] = get(asked, string(receiver, " ", o), 0) + 1
            rs = try ARM == "members" ? member_refusals(M, m, sig) : refusals(sig) catch e; Any[("harness", 0, sprint(showerror, e))] end
            for (k, l, msg) in rs
                out(k, receiver, o, string(m.name, " ", join(sig.parameters[2:end], ", ")), l, msg)
            end
        end
    end
end

# ---- the run
function part!(i)
    p = parts[i]
    try evalpart(p)
    catch e
        s = sprint(showerror, inner(e)); m = match(Regex("$(FILE):(\\d+)"), sprint(showerror, e))
        own = inner(e) isa Union{TW.DeclarationError, TW.ImplementError, TW.SurfaceError, TW.PackageCheckError, TW.BoundsCheckError}
        out(own ? "definition" : "definition-error", p.name, "definition", "", m === nothing ? 0 : parse(Int, m.captures[1]), s)
    end
end
for i in 1:length(parts) - 1
    p = parts[i]
    Base.with_logger(() -> part!(i), Base.CoreLogging.NullLogger())
    if p.name == "AFTER"
        ARM == "engine" ? foreach(q -> checked(q) && engine!(q, "AFTER"), parts[1:i-1]) : (empty!(done_inst); alternative!(i - 1; receiver_all = "AFTER"))
    else
        declared!(p)
        ARM == "engine" ? (checked(p) && engine!(p, p.name)) : ARM == "recheck" ? nothing : alternative!(i)
    end
end
if ARM == "recheck"      # (added later: every checked module read again once all are defined)
    for p in parts[1:end-1]; checked(p) && mod_of(p) isa Module && engine!(p, "RECHECK"); end
end
ARM == "members" && for (k, n) in asked; out("asked", split(k)[1], split(k)[2], "", 0, n); end
if ARM == "other"
    Base.with_logger(() -> part!(length(parts)), Base.CoreLogging.NullLogger())
    n = match(r"^module (\w+)"m, text(parts[end])).captures[1]
    P = getglobal(Main, Symbol(n))
    mainf = Base.invokelatest(getglobal, P, :main)
    for (k, l, msg) in refusals(Tuple{typeof(mainf), Vector{String}})
        out(k, "PROGRAM", "program", "main", l, msg)
    end
    # (the run: does it raise or return?)
    r = try string("returns ", one(Base.invokelatest(mainf, ["1"]), 80)) catch e; string("raises ", one(sprint(showerror, inner(e)), 160)) end
    out("run", "PROGRAM", "program", "main", 0, r)
    for (k, n) in asked; out("asked", split(k)[1], split(k)[2], "", 0, n); end
end
oks = VER == "good" ? Int[] : Int[k for k in 1:length(lines) for x in row.ok if occursin(split(x, '\n')[1], lines[k]) && !startswith(lines[k], "module A") ]
isempty(oks) || println("OK\t", ID, "\t", join([string(l, ":", part_of(l)) for l in unique(oks)], " "))
println("DONE\t", ID, "\t", VER, "\t", ARM)
