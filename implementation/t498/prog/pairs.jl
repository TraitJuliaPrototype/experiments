# Random signatures written twice (E-861): plainly, each variable at its bound (`x::S where {S<:A}`), and with chains of
# variables (`{X<:A, Y<:X, S<:Y}`), some shared between arguments, and an untyped argument's variable above another
# (`Z>:S`). The two are one signature to Julia; each reading must give one answer for both, and each kind of module must
# do the same with both definitions: define, warn, refuse.
#     julia pairs.jl <seed> <cases>          prints the pairs that differ, and the counts
using TraitWorld, Random
include("analyses.jl")
const ANALYSES_D = Dict(ANALYSES)
module P
using TraitWorld
export Sh, Er, Col, Add, A, B, Fam, Own, Boxy, area, erarea, cell, plus, decl, S0, U0
@trait Sh begin; area(s::Self)::Float64; end
@trait Er begin; @default_dynamic; erarea(s::Self)::Float64; end
@trait Col{T} begin; cell(c::Self, i::Int)::T; end
@trait Add begin; plus(a::Self, b::Self)::Self; end
struct A; end; struct B; end; struct Own; end; struct Boxy{T}; x::T; end; abstract type Fam end; struct F1 <: Fam end
for T in (A, B); @eval begin; $P.area(::$T) = 1.0; $P.erarea(::$T) = 2.0; $P.cell(::$T, i::Int) = i; $P.plus(a::$T, b::$T) = a; end; end
@implement Sh A; @implement Sh B; @implement Er A; @implement Er B; @implement Col{Int} A; @implement Add A; @implement Add B
function pf end
@declare decl(a::T, b::T)::Bool where {T<:Sh}
end
using .P
const BOUNDS = ["Any", "Real", "Int", "Fam", "Sh", "Er", "Col{Int}", "Col", "Add", "All{Sh,Er}", "All{Sh,Add}", "Union{Int,String}", "Union{Own,Int}", "Own", "AbstractVector",
    "Vector{Int}", "Vector{<:Sh}", "Callable{Tuple{Int},Int}", "Tuple{Sh,Int}", "Union{Sh,Nothing}", "Boxy{Int}", "Boxy{<:Real}", "Type{<:Sh}", "Dynamic{Sh}", "Dynamic{<:Er}", "NTuple{2,Int}"]
const SHAPES = ["S" => 10, "Vector{S}" => 2, "Type{S}" => 1, "Union{S,Nothing}" => 1, "Tuple{S,Int}" => 1, "Boxy{S}" => 1, "Vector{<:S}" => 1, "NTuple{N,S}" => 1, "AbstractArray{S,N}" => 1]
pick(r, ws) = (k = rand(r, 1:sum(last, ws)); for (x, w) in ws; k -= w; k <= 0 && return x; end)
function make(r)
    n = rand(r, 1:3); plain = String[]; chain = String[]; args = String[]; ends = Pair{String,String}[]
    for i in 1:n
        A = rand(r, BOUNDS); s = "S$i"
        if i > 1 && rand(r) < 0.15                       # an untyped argument, above the first one's variable in the chained form
            push!(args, "x$i::$s"); push!(plain, s); push!(chain, "$s>:S1"); continue
        end
        push!(args, "x$i::" * replace(pick(r, SHAPES), r"\bS\b" => s) * (i == n && rand(r) < 0.1 ? "..." : ""))
        push!(plain, "$s<:$A")
        shared = [e for e in ends if e.first == A]
        if !isempty(shared) && rand(r) < 0.7
            top = rand(r, shared).second
        else
            top = "X$i"; push!(chain, "$top<:$A"); push!(ends, A => top)
        end
        for k in 1:rand(r, 0:3); push!(chain, "Y$i$k<:$top"); top = "Y$i$k"; end
        push!(chain, "$s<:$top")
    end
    any(occursin("N", split(a, "::")[2]) && occursin(r"\bN\b", a) for a in args) && (push!(plain, "N"); push!(chain, "N"))
    kw = rand(r) < 0.15 ? "; k::Int=1" : ""
    body = rand(r, ["1", "nothing", "area(x1)", "erarea(x1)", "sin(x1)", "x1.field", "x1", "(x1, x$n)", "plus(x1, x$n)", "g(x1, x$n)", "S1"])
    f = rand(r) < 0.1 ? "decl" : rand(r) < 0.1 ? "P.pf" : "f"
    head = "$f(" * join(args, ", ") * kw * ")"
    rand(r) < 0.1 && (head = "($head::Any)")
    return ("$head where {" * join(plain, ", ") * "} = $body", "$head where {" * join(chain, ", ") * "} = $body", f)
end
const MODES = ["plain" => "", "bounded" => "@trait_module", "no_pirates" => "@trait_module bounded=false no_pirates=true", "warn" => "@warn_not_fully_typed @trait_module", "enforce" => "@enforce_fully_typed @trait_module"]
const CNT = Ref(0)
# the definition in a module of its own, in one mode: what it raised or warned (the kinds), the methods it made
function define(def, mode, f)
    nm = Symbol("Q", CNT[] += 1)
    src = "module $nm\nusing TraitWorld, Main.P\n$(mode)\n$(startswith(f, "decl") ? "import Main.P: decl" : "")\ng(a::T, b::T) where {T} = a\n$(f == "f" ? "export f" : "")\n$def\nend"
    w0 = Base.get_world_counter(); out = Pipe(); said = ""
    err = nothing
    path, io = mktemp()
    try
        redirect_stderr(io) do
            Base.CoreLogging.with_logger(Base.CoreLogging.SimpleLogger(io)) do
                try Core.eval(Main, Meta.parse(src)) catch e; err = e; end
            end
        end
    finally close(io); said = read(path, String); rm(path); end
    err isa LoadError && (err = err.error)
    M = isdefined(Main, nm) ? Base.invokelatest(getglobal, Main, nm) : nothing
    ms = Method[]
    if M isa Module
        for name in names(M; all = true)
            g = Base.invokelatest(isdefined, M, name) ? Base.invokelatest(getglobal, M, name) : nothing
            (g isa Function && name !== :g && name !== :eval && name !== :include) && append!(ms, [m for m in Base.invokelatest(methods, g) if m.module === M])
        end
        for g in (f == "decl" ? (P.decl,) : f == "P.pf" ? (P.pf,) : ()), m in Base.invokelatest(methods, g); m.module === M && !(m in ms) && push!(ms, m); end
        for mm in Base._methods_by_ftype(Tuple{typeof(Core.kwcall),Any,Vararg{Any}}, -1, Base.get_world_counter()); mm.method.module === M && push!(ms, mm.method); end
    end
    kinds = sort!([m.match for m in eachmatch(r"pirate|ambigu|not fully typed|unbound|outside|wider|disjoint|no declared|declares type variable|uses `", said)])
    return (err === nothing ? "defined" : string(nameof(typeof(err)), err isa ErrorException ? ": " * err.msg : ""), kinds, sort!(ms; by = m -> (string(m.name) |> s -> replace(s, r"\d+" => ""), m.primary_world)), said, err)
end
const SKIP = Set(["hook_before", "hook_after", "callform", "written_method", "written_of_form", "bounded_head", "code_text", "pirate_text", "positional_sig", "expansion", "callable_unbound", "edit_keys", "function_type", "reach_key", "function_of_method", "membership_calls", "signature_not_rule6", "declared_cheap"])
norm(s) = replace(s, r"Main\.Q\d+" => "Q", r"\"#f#\d+\"" => "f")
same_types(a, b) = (body(T) = (u = Base.unwrap_unionall(T); q = u.parameters[1] === typeof(Core.kwcall) ? 4 : 2;
    Base.rewrap_unionall(Tuple{Int, u.parameters[q:end]...}, T)); body(a) == body(b))
function compare!(diffs, a, b)      # the readings of one method against its other writing's
    for (name, g) in ANALYSES
        name in SKIP && continue
        x, y = norm(answer(g, a)), norm(answer(g, b))
        x == y || (name in ("box_signature", "check_signature") && (try same_types(g(a), g(b)) catch; false end)) || push!(diffs, (name, x, y))
    end
    ex(m) = try expansion(m) catch e; "RAISES " * first(sprint(showerror, e), 120) end
    x, y = ex(a), ex(b)
    (x isa String ? x == y : (y isa Vector && length(x) == length(y) && all(same_types.(x, y)))) || push!(diffs, ("expansion", string(x), string(y)))
    kinds(m) = (r = answer(ANALYSES_D["declared_cheap"], m); [x.match for x in eachmatch(r"\(:\w+", r)])
    kinds(a) == kinds(b) || push!(diffs, ("declared_cheap", string(kinds(a)), string(kinds(b))))
    ask(g, m) = try string(isempty(g(m))) catch e; "RAISES " * first(sprint(showerror, e), 120) end
    x, y = ask(m -> TW._signature_not_rule6(m.sig), a), ask(m -> TW._signature_not_rule6(m.sig), b); x == y || push!(diffs, ("signature_not_rule6", x, y))
    x, y = ask(TW._callable_unbound, a), ask(TW._callable_unbound, b); x == y || push!(diffs, ("callable_unbound", x, y))
end
function main(seed, cases)
    r = Xoshiro(seed); counts = Dict{String,Int}(); add(k, n = 1) = (counts[k] = get(counts, k, 0) + n)
    for c in 1:cases
        a, b, f = make(r); diffs = Tuple{String,String,String}[]
        for (mode, opt) in MODES
            ra, rb = define(a, opt, f), define(b, opt, f)
            add("definitions, $mode"); 
            for (r1, w) in ((ra, "plainly written"), (rb, "with chains"))
                occursin(r"^(ErrorException|TypeError|MethodError|UndefRefError|UndefVarError|BoundsError)", r1[1]) && (add("raises an internal error, $w, $mode"); push!(diffs, ("INTERNAL ERROR $w", r1[1], first(sprint(showerror, r1[5]), 200))))
            end
            ra[1] == rb[1] || (push!(diffs, ("definition, $mode", ra[1], rb[1])); add("definition differs, $mode"))
            ra[2] == rb[2] || (push!(diffs, ("said, $mode", string(ra[2]), string(rb[2]))); add("said differs, $mode"))
            length(ra[3]) == length(rb[3]) || (push!(diffs, ("methods, $mode", string(length(ra[3])), string(length(rb[3])))); add("number of methods differs, $mode"))
            if mode == "plain" && length(ra[3]) == length(rb[3])
                add("method pairs", length(ra[3]))
                for (x, y) in zip(ra[3], rb[3])
                    same_types(x.sig, y.sig) || (add("pairs Julia calls different"); push!(diffs, ("NOT THE SAME SIGNATURE", string(x.sig), string(y.sig))); continue)
                    n0 = length(diffs); compare!(diffs, x, y)
                    for d in diffs[n0+1:end]; add("reading differs: " * d[1]); end
                end
            end
        end
        if !isempty(diffs)
            add("cases that differ"); println("\n", a, "\n", b); for d in unique(diffs); println("    ", d[1], ": ", first(d[2], 300), "\n         => ", first(d[3], 300)); end
        end
    end
    println("\n== seed $seed, $cases cases"); for k in sort!(collect(keys(counts))); println("COUNT\t", k, "\t", counts[k]); end
end
main(parse(Int, ARGS[1]), parse(Int, ARGS[2]))
