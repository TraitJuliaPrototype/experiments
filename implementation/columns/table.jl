# Each function of Groups at each column under each rule, against v1.13.2.
#   one.sh table.jl <version's file> <the judge's log> [variant of variants.jl]
# A line `T  column  function  rule  verdict  by  note`. Verdicts: right (taken, the judge's value); raises (taken, and the judge raises too); WRONG (taken, and not what the judge
# says); lost (refused, the judge has a value); stopped (refused, the judge raises). `by`: bound (the call is refused today too) or rule.
#       or build (a checked caller's line: the call does not build into a binary, at `Any` and `Real`; so under each rule, and no matter of unions)
# Rules: today; B (B' at the line of a checked caller; from a script it is `today`); C; Ci; S and O with the annotations that the check asks for.
const PLAIN = false
using TraitWorld
include("rules.jl"); const R = Rules
include("data.jl")
include("variants.jl")
const FILE = joinpath(@__DIR__, ARGS[1]); R.SOURCES["Groups.jl"] = FILE; const WORDING = length(ARGS) > 2 ? ARGS[3] : "first"
redirect_stderr(devnull) do; include_string(Main, VARIANT[WORDING](replace(read(FILE, String), "@enforce_fully_typed @trait_module" => "@warn_not_fully_typed @trait_module")), "Groups.jl"); end
haskey(SCRIPT_MEMBERS, WORDING) && Core.eval(Main, :(@implement $(getfield(Main.Groups, SCRIPT_MEMBERS[WORDING])) OneOf{Union{Int,String}}))
judge = Dict{Tuple{String,String},Vector{String}}()
for l in eachline(joinpath(@__DIR__, ARGS[2])); startswith(l, "J\t") || continue; p = split(l, '\t'); judge[(p[2], p[3])] = String.(p[4:5]); end
Base.invokelatest() do
    G = Main.Groups
    ms = R.B.named_methods(G)
    Ds = [r => R.decide(R.RULES[r], ms; stated = Any[R.STATED; Any[getfield(G, n) for n in get(STATE, WORDING, [])]]) for r in (:today, :B, :C, :Ci, :S, :O)]
    for (r, D) in Ds, m in ms
        (r === :today || r === :B) && continue
        println("D\t$r\t$(m.name) line $(m.line)\tclosed ", join(["$n ($w)" for (n, w) in D.closed[m]], ", "), r in (:S, :O) ? "\tasked " * join(R.asked(D, m), ", ") : "")
    end
    # B' and today at a checked caller: one caller for each mixed call, in a package of its own, read by the shipped check; B' also reads the method called at the call's types
    C = Module(:Callers); Core.eval(C, :(using TraitWorld)); Core.eval(C, :(using Main.Groups)); Core.eval(C, :(@warn_not_fully_typed @trait_module))
    mixed(m, g, types) = any(b -> R.B.several(b.second), R.binds(m, Tuple{Core.Typeof(g),types...}))
    callers = Dict{Tuple{String,String},Symbol}()
    for (n, v) in COLUMNS, f in CALLS
        g, args = call(G, f, v); types = map(Core.Typeof, args); m = R.lets_in(Ds[1][2], g, types)[1]
        (m === nothing || !mixed(m, g, types)) && continue
        c = callers[(n, f)] = Symbol("c", length(callers) + 1); as = [Symbol("a", i) for i in eachindex(types)]
        Core.eval(C, Expr(:function, Expr(:(::), Expr(:call, c, [Expr(:(::), as[i], types[i]) for i in eachindex(types)]...), :Any), Expr(:block, Expr(:call, g, as...))))
        Core.eval(C, Expr(:export, c))
    end
    callerfault = Base.invokelatest() do
        Dict(v.method.name => v.faults for v in R.B.check_bounds(C).verdicts if !isempty(v.faults))
    end
    flat(x) = first(replace(string(x), r"\s+" => " "), 120)
    for (n, v) in COLUMNS, f in CALLS
        g, args = call(G, f, v); j = judge[(n, f)]; types = map(Core.Typeof, args)
        first_m = R.lets_in(Ds[1][2], g, types)[1]
        for (r, D) in Ds
            m, why = R.lets_in(D, g, types)
            if m !== nothing && r === :B && haskey(callers, (n, f))
                fs, own = get(callerfault, callers[(n, f)], R.B.BoundsFault[]), R.line_faults(m, Tuple{Core.Typeof(g),types...})
                if !isempty(fs) || !isempty(own)
                    m = nothing; why = (isempty(fs) ? "only the method read at the call's types says it: " * flat(own[1].what) : "the shipped check's line: " * flat(fs[1].what))
                end
            end
            if m === nothing
                println("T\t$n\t$f\t$r\t", j[1] == "value" ? "lost" : "stopped", "\t", first_m === nothing ? "bound" : occursin("does not build", why) ? "build" : "rule", "\t", why)
            else
                o = split(outcome((a...) -> Base.invoke(g, m, a...), args), '\t')
                println("T\t$n\t$f\t$r\t", o[1] == j[1] && (o[1] == "raises" || o[2] == j[2]) ? (o[1] == "value" ? "right" : "raises") : "WRONG", "\t\t", o[1] == "value" && o[2] == j[2] ? "" : o[2])
            end
        end
    end
end
