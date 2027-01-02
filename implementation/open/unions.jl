# The count that the decision on unions waits for: of the methods that name a type variable, which are right where a call binds it to a union
# (`check_fully_typed(M; unions = true)`), and of each other one the lines that need one type. Lines for unions.py, which counts them.
#     julia --project=<..> unions.jl port <module> | comp <package> | lib <shard> <of> | programs <shard> <of>
#   M <module> <file:line> <name> <exported|internal> <all named variables> <those a call may bind to a union> <those that take one> <takes|one|alone|refused>
#     (alone: no named variable that a call may bind to a union; refused: does not pass the check as shipped, not asked)
#   F <the same first three> <own: the line is in the method's own text|in: in a method it calls> <kind> <file:line> <the message> <the source line>
#   N <the same first three> <the method called>.<its variable> <file:line> <the source line>
#   R <module> <file:line> <name> <takes|one> <value|raises|other|no sample> <the error>    a program's method, called at a union of two types
using TraitWorld
const TW = TraitWorld; const B = TW.Bounds
const KIND = ARGS[1]
one(s, n = 600) = first(replace(string(s), r"\s+" => " "), n)
const LINES = Dict{String,Vector{String}}()
line(f, l) = (v = get!(() -> isfile(f) ? readlines(f) : String[], LINES, f); 1 <= l <= length(v) ? strip(v[l]) : "")
at(f, l) = string(basename(string(f)), ":", l)
fname(m) = m.name === :kwcall && (u = Base.unwrap_unionall(m.sig).parameters; length(u) >= 3 && isdefined(u[3], :instance)) ? string(Base.unwrap_unionall(m.sig).parameters[3].instance) : string(m.name)
named(m) = (s = m.sig; n = String[]; while s isa UnionAll; startswith(string(s.var.name), '#') || push!(n, string(s.var.name, s.var.ub === Any ? "" : "<:$(s.var.ub)")); s = s.body; end; n)
# the last line of a method's own text
function last_line(m::Method)
    src = try Base.uncompressed_ast(m) catch; return Int(m.line) end
    l = Int(m.line)
    for pc in eachindex(src.code)
        di = try Base.IRShow.buildLineInfoNode(src.debuginfo, m, pc) catch; continue end
        isempty(di) || Symbol(di[1].file) !== m.file || (l = max(l, Int(di[1].line)))
    end
    return l
end
naming(M, kinds) = [(m, k) for (m, k) in TW._package_methods(M) if k in kinds && m.sig isa UnionAll && !isempty(named(m))]
function report(name, M, src = nothing; pairs = nothing, ms = naming(M, (:public, :foreign, :internal)), U = B.UnionCheck())
    text(f, l) = src === nothing ? line(string(f), l) : src
    by = IdDict{Method,Any}(v.method => v for v in B.check_unions(Method[m for (m, _) in ms]; U))
    for (m, k) in ms
        v = get(by, m, nothing); w = at(m.file, m.line)
        state = v !== nothing ? (B.takes_unions(v) ? "takes" : "one") : !B.passes_alone(U, m) ? "refused" : "alone"
        pairs === nothing || v === nothing || run_at_union(name, v, pairs)
        println(join(("M", name, w, fname(m), k === :internal ? "internal" : "exported", one(join(named(m), ", "), 200), v === nothing ? "" : join((p.first for p in v.vars), ","), v === nothing ? "" : join(v.open, ","), state, one(m.sig, 300)), '\t'))
        state == "one" || continue
        to = last_line(m); own(f) = f.file === m.file && m.line <= f.line <= to ? "own" : "in"
        for f in unique(f -> (f.kind, string(f.what), f.line), v.reading.faults); println(join(("F", name, w, fname(m), own(f), f.kind, at(f.file, f.line), one(f.what), one(text(f.file, f.line), 200)), '\t')); end
        for n in v.unmet; println(join(("N", name, w, fname(m), string(n.method.name, ".", n.var, " at ", at(n.method.file, n.method.line)), at(n.file, n.line), one(text(n.file, n.line), 200)), '\t')); end
    end
    flush(stdout)
end
# --- a method called at a union: an argument of each type, both types in each container (`k` turns which comes first) ---
const PAIRS = Any[(Int, String), (Float64, Float32), (Int, Int8)]
struct NoSample <: Exception; end
other(U, k) = (us = Base.uniontypes(U); us[mod1(k, length(us))])
function sample(@nospecialize(T), k)
    T isa Union && return sample(other(T, k), k)
    T isa DataType && T.name === Type.body.name && return T.parameters[1]
    T === Int && return k; T === Int8 && return Int8(k); T === Float64 && return k + 0.5; T === Float32 && return k + 0.5f0; T === String && return "s$k"
    T === Bool && return isodd(k); T === Char && return 'a' + k; T === Symbol && return :a; T === UnitRange{Int} && return 1:2; T === Nothing && return nothing; T === Any && return k
    isconcretetype(T) && T <: Number && return T(k)
    # (two arguments of one type hold the same keys, and values that are not in the same order)
    T <: Array && T isa DataType && (E = eltype(T); return ndims(T) == 1 ? E[sample(E, k), sample(E, k + 1), sample(E, k)] : E[sample(E, k) sample(E, k + 1); sample(E, k + 1) sample(E, k)])
    T <: Dict && (K = keytype(T); return T(Pair{K,valtype(T)}[sample(K, 1) => sample(valtype(T), k), sample(K, 2) => sample(valtype(T), k + 1)]))
    T <: Set && return T([sample(eltype(T), 1), sample(eltype(T), 2)])
    T <: Tuple && T isa DataType && return ntuple(i -> sample(fieldtype(T, i), k + i - 1), fieldcount(T))::T
    T <: Pair && return T(sample(T.parameters[1], k), sample(T.parameters[2], k + 1))
    T <: NamedTuple && isconcretetype(T) && return T(ntuple(i -> sample(fieldtype(T, i), k + i - 1), fieldcount(T)))
    T isa DataType && T.name === (Base.unwrap_unionall(Callable)).name && (R = T.parameters[2]; r = sample(R, k); return (args...) -> r)
    T isa DataType && T.name in map(X -> Base.unwrap_unionall(X).name, (Iterable, Indexable)) && return sample(Vector{T.parameters[1]}, k)
    isconcretetype(T) && fieldcount(T) == 0 && return T()
    isconcretetype(T) && !isempty(methods(T)) && return T(ntuple(i -> sample(fieldtype(T, i), k + i - 1), fieldcount(T))...)
    throw(NoSample())
end
function run_at_union(name, v, pairs)
    say(o, e = "") = println(join(("R", name, at(v.method.file, v.method.line), fname(v.method), B.takes_unions(v) ? "takes" : "one", o, one(e, 300)), '\t'))
    v.method.name === :f || return
    t = v.method.sig
    try
        while t isa UnionAll
            i = findfirst(p -> p.first === t.var.name, v.vars); ub = t.var.ub
            p = findfirst(((A, C),) -> A <: ub && C <: ub, pairs); p === nothing && throw(NoSample())
            t = t{i === nothing ? pairs[p][1] : Union{pairs[p]...}}
        end
        calls = [Any[sample(t.parameters[i], k + i) for i in 2:length(t.parameters)] for k in 0:1]
        for c in calls
            m = Base._which(Tuple{t.parameters[1],map(typeof, c)...}; world = Base.get_world_counter(), raise = false)
            m !== nothing && m.method === v.method || throw(NoSample())
            try Base.invokelatest(t.parameters[1].instance, c...) catch e
                e isa Union{MethodError,TypeError} && return say("raises", sprint(showerror, e))
                return say("other", sprint(showerror, e))
            end
        end
        say("value")
    catch e; e isa NoSample ? say("no sample") : say("no sample", sprint(showerror, e)) end
end
if KIND == "port"
    @eval using TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations
    const NAME = Symbol(ARGS[2])
    M = NAME === :TableCore ? TraitTables.TableCore : NAME === :CSVCore ? TraitCSV.CSVCore : NAME in (:PlotCore, :Backend) ? getglobal(TraitMakie, NAME) : only(m for m in Base.loaded_modules_array() if nameof(m) === NAME)
    Base.invokelatest(report, string(NAME), M)
elseif KIND == "comp"
    Base.invokelatest(report, ARGS[2], Base.require(Main, Symbol(ARGS[2])))
elseif KIND == "lib"
    # the library has no module in a fully typed mode, and a check takes its own methods for machinery. `BaseTraits`, the traits of Base and their
    # methods, is the part written as trait code: asked here as a package's, method by method (a reading that does not end loses the rest of its part)
    Base.invokelatest() do
        ms = sort!(naming(TW.BaseTraits, (:machinery,)); by = x -> (string(x[1].file), x[1].line, string(x[1].sig))); U = B.UnionCheck(); sh, of = parse(Int, ARGS[2]), parse(Int, ARGS[3])
        for (i, mk) in enumerate(ms); i % of == sh || continue; println("L\t", i, "\t", length(ms), "\t", mk[1].name, "\t", at(mk[1].file, mk[1].line)); flush(stdout); report("BaseTraits", TW.BaseTraits; ms = [mk], U); end
    end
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
            ps = PAIRS
            w == "Shape" && (Core.eval(Main, Meta.parse("module In$n\nusing TraitWorld\nimport ..$n: Shape, area\nstruct Sq end\nstruct Ci end\narea(x::Sq)::Float64 = 1.0\narea(x::Ci)::Float64 = 2.0\n@implement Shape Sq\n@implement Shape Ci\nend"));
                             ps = Any[PAIRS; Base.invokelatest(() -> (X = getglobal(Main, Symbol("In", n)); (getglobal(X, :Sq), getglobal(X, :Ci))))])
            Base.invokelatest(report, n, getglobal(Main, Symbol(n)), l; pairs = ps)
        end
    end
end
println("DONE")
