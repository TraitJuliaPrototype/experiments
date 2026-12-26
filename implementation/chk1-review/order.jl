# chk1-review: does what the session checked before decide a verdict? The case of DR:entry-trait after each other case, in a process of its own.
using TraitWorld; const TW = TraitWorld
const C = Any[]
long(l) = (m = match(r"^((?:@inline )?[\w.!]+\(.*?\)::.*? where \{.*?\}+) = (.*)$", l); m === nothing ? l : "function $(m[1])\nreturn $(m[2])\nend")
longs(s) = join(long.(split(s, '\n')), "\n")
c(n, want, body, calls...; dep = "", plain = "", after = "", mode = "@enforce_fully_typed", kind = "") = push!(C, (; n, want, body, calls, dep, plain, after, mode, kind))
include(joinpath(@__DIR__, "hand2.jl"))
unwrap(e) = e isa LoadError ? unwrap(e.error) : e
function verdict(q, k)
    try
        Base.with_logger(Base.CoreLogging.NullLogger()) do
            isempty(q.plain) || include_string(Main, "module P$k\n$(q.plain)\nend"); isempty(q.dep) || include_string(Main, "module D$k\nusing TraitWorld\n$(q.mode) @trait_module\n$(longs(q.dep))\nend")
            include_string(Main, "module X$k\nusing TraitWorld\n$(isempty(q.dep) ? "" : "using ..D$k; const D = D$k")\n$(isempty(q.plain) ? "" : "using ..P$k; const P = P$k")\n@enforce_fully_typed @trait_module\n$(longs(q.body))\nend")
        end; "pass"
    catch e; e = unwrap(e); e isa TW.PackageCheckError ? "refused" : "ERROR" end
end
target = only(q for q in C if q.n == "DR:entry-trait"); k = 1000
n = parse(Int, ARGS[1]); r0 = verdict(target, 999); println("alone: ", r0); flush(stdout)
prev = r0
for (i, q) in enumerate(C)
    i % 2 == n || continue
    v = verdict(q, i); isempty(q.after) || try include_string(Main, replace(q.after, "X." => "X$i.")) catch end
    if v == "pass"; for x in q.calls; try Base.invokelatest(include_string, getglobal(Main, Symbol("X$i")), x) catch end; end; end
    global k += 1; r = verdict(target, k)
    r == prev || println("after ", q.n, ": ", prev, " → ", r); flush(stdout); global prev = r
end
