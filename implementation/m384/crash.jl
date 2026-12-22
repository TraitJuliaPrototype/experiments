# The crash: one instance at a type with no hash, then a few with one, until the index grows.
#     julia --project=env crash.jl
using Pm384
kept = get(ENV, "PM384_NONE", "") == "1" ? 1 : 0      # the control keeps the instance at `S`
for k in 16:32
    f = getfield(Pm384, Symbol(:grow, k)); m = only(methods(f))
    Pm384.inst(f, Union{Int8,Int16})
    for i in 1:16; Pm384.inst(f, Tuple{Val{i}}); end
    s = m.specializations; n = count(!isnothing, s)
    println("grow", k, ": ", n, " instances", n == k + 17 + kept ? "" : " (WRONG: $(k + 17 + kept) expected)"); flush(stdout)
end
println("no crash")
