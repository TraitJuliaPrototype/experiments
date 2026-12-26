# gates n288 to n292: the pairs of declared.jl whose name matches, in this process: a right program passes and returns, a wrong one is refused.
if !isdefined(TraitWorld, :Bounds)      # (the library as users get it has no engine: the gate again in a process where it is compiled in)
    haskey(ENV, "PAIRS_ENGINE") && (println("FAIL, no engine"); exit(1))
    env = ("JULIA_LOAD_PATH" => string("@:", joinpath(@__DIR__, "..", "ne10", "prefs-on"), ":@stdlib"), "PAIRS_ENGINE" => "1")
    exit(success(pipeline(addenv(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(abspath(PROGRAM_FILE))`, env...); stdout, stderr)) ? 0 : 1)
end
const OPEN = ["V:eachindex", "Y:any/wrong"]      # (README, "What is refused still"; finding 881)
const CASES = Any[]
long(l) = (m = match(r"^((?:@inline )?[\w.!]+\(.*?\)::.*? where \{.*?\}+) = (.*)$", l); m === nothing ? l : "function $(m[1])\nreturn $(m[2])\nend")
c(n, want, body, calls...; dep = "", plain = "", k...) = push!(CASES, (; n, want, body, calls, dep, plain))
include("declared.jl")
include(joinpath(@__DIR__, "..", "turn", "stated.jl"))
unwrap(e) = e isa LoadError ? unwrap(e.error) : e
trait_module(name, body, dep) = include_stated(Main, "module $name\nusing TraitWorld$dep\n@enforce_fully_typed @trait_module\n$(join(long.(split(body, '\n')), "\n"))\nend")
function verdict(k, q)
    try
        Base.with_logger(Base.CoreLogging.NullLogger()) do
            isempty(q.plain) || include_string(Main, "module P$k\n$(q.plain)\nend")
            isempty(q.dep) || trait_module("D$k", q.dep, "")
            trait_module("X$k", q.body, (isempty(q.dep) ? "" : "; using ..D$k; const D = D$k") * (isempty(q.plain) ? "" : "; using ..P$k; const P = P$k"))
        end
        return :pass, ""
    catch e
        e = unwrap(e); return e isa TraitWorld.PackageCheckError ? :refuse : :error, sprint(showerror, e)
    end
end
# `says`: a name and a text its refusal holds
function pairs_gate(name, rx::Regex, says = Pair{String,String}[])
    bad = String[]; n = 0
    for (k, q) in enumerate(CASES)
        (occursin(rx, q.n) && !(q.n in OPEN)) || continue
        n += 1; v, why = verdict(k, q)
        v === q.want || (push!(bad, "$(q.n): $v, not $(q.want): $(first(why, 500))"); continue)
        v === :pass && for x in q.calls
            try Base.invokelatest(include_string, Base.invokelatest(getglobal, Main, Symbol("X$k")), x) catch e; push!(bad, "$(q.n): $x raises $(first(sprint(showerror, unwrap(e)), 200))") end
        end
        for (m, t) in says; m == q.n && !contains(why, t) && push!(bad, "$m: its refusal does not say `$t`: $(first(why, 500))"); end
    end
    n > 0 || push!(bad, "no pair")
    foreach(b -> println("FAIL ", b), bad)
    println(name, isempty(bad) ? ": OK ($n pairs)" : ": FAILED ($(length(bad)) of $n)"); exit(isempty(bad) ? 0 : 1)
end
