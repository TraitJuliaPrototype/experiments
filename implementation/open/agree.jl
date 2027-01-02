# The check with unions against the model and against runs: random programs of the model's generator (`compare open`, ../../formal/Compare.lean) that the
# check as shipped takes whole.
# (A method or membership that the model refuses is left out first, else few programs are taken whole.)
# - Each method's variables that take a union, by the build (`check_unions`) and by the model's option `Ci` (`World.decideMethod`).
# - Each call of the program that enters a method with such a variable at a union: does it raise? Where the check says that the method takes one, none may.
#     julia agree.jl <binary> <seed> <from> <to>        COUNT lines, and SHOW blocks of what does not fit
using TraitWorld
const TW = TraitWorld; const B = TW.Bounds
const BIN, SEED, FROM, TO = ARGS[1], ARGS[2], ARGS[3], ARGS[4]
struct Prog; id::String; full::Bool; defs::Vector{Vector{String}}; calls::Vector{Vector{String}}; open::Dict{Int,Vector{Symbol}}; end
function programs(io)
    out = Prog[]
    for l in eachline(io)
        p = String.(split(l, '\t')); t = p[1]
        t == "PROGRAM" ? push!(out, Prog(p[2], p[3] == "full", [], [], Dict())) :
        t == "CALL" ? push!(out[end].calls, p[2:end]) :
        t == "OPEN" ? (out[end].open[parse(Int, p[2])] = Symbol.(split(p[3], ','; keepempty = false))) :
        t in ("METHOD", "MEMBER", "TYPE") && push!(out[end].defs, p)
    end
    return out
end
errtop(e) = (while e isa LoadError; e = e.error; end; e)
say(e) = first(replace(sprint(showerror, e), '\n' => " | "), 300)
const NOW = Ref{Any}(nothing)
define(M, k) = (Core.eval(M, Meta.parseall(NOW[].defs[k][end]; filename = "prog", lineno = k)); nothing)
const COUNTS = Dict{String,Int}()
count!(k) = COUNTS[k] = get(COUNTS, k, 0) + 1
taken(p) = [k for (k, d) in enumerate(p.defs) if d[2] == "taken"]
const MADE = Ref(0); const SHOWN = Dict{String,Int}()
function make(p)
    NOW[] = p; n = "P$(MADE[] += 1)"
    names = filter!(x -> !(x in ("a", "b", "x", "y", "z")), unique(String[m.captures[1] for d in p.defs[taken(p)] for m in eachmatch(r"(?:^struct |^@trait |^function |begin |; )(\w+)[({ ;]", d[end])]))
    src = "module $n\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport $(join(names, ", "))\n" * join(("Main.define(@__MODULE__, $k)\n" for k in taken(p))) * "end"
    try Core.eval(Main, Meta.parse(src)) catch; return nothing end
    return Base.invokelatest(getglobal, Main, Symbol(n))
end
function show_it(kind, p, text)
    (SHOWN[kind] = get(SHOWN, kind, 0) + 1) <= 3 || return
    println("SHOW\t$kind\t$(p.id)\n   ", text); foreach(((k, d),) -> println("   $k  ", d[end], haskey(p.open, k) ? "    # the model: open $(join(p.open[k], ","))" : ""), ((k, p.defs[k]) for k in taken(p))); println("END"); flush(stdout)
end
function ask(p)
    M = make(p)
    M === nothing && return count!("programs refused as shipped")
    count!("programs taken whole")
    ms = Method[]; Base.visit(m -> (m isa Method && m.module === M && m.file === :prog && p.defs[m.line][1] == "METHOD" && push!(ms, m); nothing), Core.methodtable)
    by = IdDict{Method,Any}()
    for v in B.check_unions(ms)
        by[v.method] = v; theirs = get(p.open, Int(v.method.line), Symbol[])
        for (x, _) in v.vars
            k = "variables: model $(x in theirs ? "takes a union" : "one type"), build $(x in v.open ? "takes a union" : "one type")"
            count!(k); (x in theirs) == (x in v.open) || show_it(k, p, "$(v.method.name) at line $(v.method.line), $x: $(x in v.open ? "" : B.one_type_line(v))")
        end
    end
    for c in p.calls
        isdefined(M, Symbol(c[3])) || continue          # (each of its methods was left out)
        args = Core.eval(M, Meta.parse("(" * c[end] * ",)")); f = getglobal(M, Symbol(c[3]))
        m = Base._which(Tuple{typeof(f),map(typeof, args)...}; world = Base.get_world_counter(), raise = false)
        m === nothing && continue
        v = get(by, m.method, nothing); v === nothing && continue
        env = Any[m.sparams...]; names = Symbol[]; t = m.method.sig; while t isa UnionAll; push!(names, t.var.name); t = t.body; end
        at = Symbol[n for (n, x) in zip(names, env) if any(p -> p.first === n, v.vars) && B.several(x)]
        isempty(at) && (count!("calls at one type"); continue)
        e = try Base.invokelatest(f, args...); nothing catch e; errtop(e) end
        ok = issubset(at, v.open); how = e === nothing ? "a value" : string(nameof(typeof(e)))
        k = "calls at a union: the check says $(ok ? "it takes one" : "one type"), the run gives $how"
        count!(k); (e === nothing) == ok || e isa StackOverflowError || show_it(k, p, "$(c[3])($(c[end])): $(e === nothing ? "a value" : say(e))$(ok ? "" : ". The check: " * B.one_type_line(v))")
    end
end
for p in programs(IOBuffer(read(`$BIN open $SEED $FROM $TO`)))
    p.full || continue
    try Base.invokelatest(ask, p) catch e; count!("tool: " * first(say(errtop(e)), 120)) end
end
for (k, n) in sort!(collect(COUNTS)); println("COUNT\t$n\t$k"); end
println("DONE")
