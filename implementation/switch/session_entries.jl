# rows of the corpus one after another in one session: the time of each, and the entries the engine read for it. TW_ROOT: the arm's root.
#     TW_ROOT=<wt/switch-root|wt/switch-base-root> FTA2_PROGRESS=1 julia --project=<TraitWorld> session_entries.jl <row ids…>      (engine on, by the preference)
using TraitWorld
const D = joinpath(ENV["TW_ROOT"], "experiments/implementation/must-refuse/rows")
const RS = Dict(r.id => r for r in (Base.include(Module(), joinpath(D, f)) for f in readdir(D) if endswith(f, ".jl")))
for id in ARGS
    f = tempname(); t = @elapsed open(f, "w") do io; redirect_stderr(io) do; try include_string(Main, RS[id].package) catch; end; end; end
    ls = filter(startswith("[bounds]"), readlines(f)); c = Dict{String,Int}(); for l in ls; k = join(split(l)[2:4], " ")[1:end]; c[k] = get(c, k, 0) + 1; end
    println(id, " ", round(t; digits = 1), " s, entries read ", length(ls), ", distinct ", length(c), ": ", join([string(split(k)[1], "x", v) for (k, v) in sort(collect(c); by = last, rev = true)][1:min(end, 12)], " ")); flush(stdout)
end
