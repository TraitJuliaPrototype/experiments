# The review of FT-S1 (2026-12-12): where ODECore's package check spends its time, by a sampling profile.
#     julia --startup-file=no --project=<env-odecore-fts1> profile_odecore.jl
using ODECore, TraitWorld, Profile
println("profile: julia ", Base.GIT_VERSION_INFO.commit_short, ", TraitWorld ", readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`),
        "; node ", gethostname(), "; load ", strip(read("/proc/loadavg", String)))
# count the package checks (`_check_methods`) by depth, and the time in each, by wrapping the walk's narrowing
Profile.init(n = 30_000_000, delay = 0.005)
t = time()
r = Profile.@profile TraitWorld.check_fully_typed(ODECore; own = true)
println("check: ", round(time() - t; digits = 1), " s; entries ", length(r.methods), "; narrowed lines ", sum(c -> length(c.narrowed), r.methods; init = 0))
data = Profile.fetch(include_meta = false)
names = Dict{UInt64,Vector{Symbol}}()
fnames(ip) = get!(names, ip) do
    [Symbol(sf.func) for sf in Profile.lookup(ip)]
end

# only the samples inside the check (the profile samples every thread); a level of narrowing is one more body frame of
# `_check_methods` (a keyword function: its body is `#_check_methods#N`); each sample is put to its innermost phase
phases = [:closed_check => "closed check (inference, verification)", :closed_drop! => "closed_drop!", :_build_base => "_build_base",
          :_unopt => "walk: a reading apart (_unopt)", :_may_return_at_bound => "walk: _may_return_at_bound",
          :_dispatch_tests => "walk: _dispatch_tests", :_test_of => "walk: _test_of", :_walk_tests => "walk: other",
          :_judge_results => "rule 10 (_judge_results), not in the above", :_package_methods => "surface"]
isbody(n::Symbol) = (s = string(n); startswith(s, "#_check_methods#"))
inside = 0; bydepth = Dict{Int,Int}(); byphase = Dict{Tuple{Int,String},Int}()
children = Dict{Tuple{String,String,String},Int}()
sample = UInt64[]
function account!(s)
    isempty(s) && return
    fs = Symbol[]
    for ip in s; append!(fs, fnames(ip)); end      # leaf first
    any(n -> occursin("check_fully_typed", string(n)), fs) || return
    global inside += 1
    d = count(isbody, fs)
    bydepth[d] = get(bydepth, d, 0) + 1
    ph = "other"
    for n in fs
        i = findfirst(p -> p.first === n, phases)
        i === nothing || (ph = phases[i].second; break)
    end
    byphase[(d, ph)] = get(byphase, (d, ph), 0) + 1
    if ph == "walk: other" || ph == "other"
        i = findfirst(n -> occursin("_walk_tests", string(n)) || startswith(string(n), "#_check_methods#"), fs)
        if i !== nothing && i > 1
            key = (ph, string(fs[i]), string(fs[i - 1]))
            children[key] = get(children, key, 0) + 1
        end
    end
end
for x in data
    if x == 0
        account!(sample); empty!(sample)
    else
        push!(sample, x)
    end
end
account!(sample)
println("samples inside the check: ", inside, " (0.005 s each: ", round(inside * 0.005; digits = 1), " s)")
println("by the level of narrowing (body frames of `_check_methods`: 1 = the entries' check, 2 = a narrowed branch, 3 = a branch in a branch):")
for d in sort(collect(keys(bydepth)))
    println("  level ", d, ": ", bydepth[d], " (", round(100 * bydepth[d] / inside; digits = 1), " %)")
    for ((dd, ph), n) in sort(collect(byphase); by = x -> -x[2])
        dd == d && println("      ", rpad(ph, 44), n, " (", round(100 * n / inside; digits = 1), " %)")
    end
end
println("inside \"walk: other\" and \"other\": the callee of `_walk_tests` (or of `_check_methods`'s body) on the sample's path, the first 25:")
for ((ph, par, ch), n) in first(sort(collect(children); by = x -> -x[2]), 25)
    println("  ", rpad(ph, 12), rpad(par, 22), rpad(ch, 40), n, " (", round(100 * n / inside; digits = 1), " %)")
end
