# W-176: inside the membership activation of the last package named (after loading the others): the samples on
# the main thread under `jl_membership_dispatch_walk` and `jl_activate_memberships`, by the frame just below the
# entry (what the walk calls) and by the innermost frame (where the time is). A report.
#   julia --project=<env> walk_profile.jl Pkg1 ... PkgN
using Profile
for p in ARGS[1:end-1]
    Core.eval(Main, :(using $(Symbol(p))))
end
last = Symbol(ARGS[end])
Profile.init(n = 10^7, delay = 0.0002)
t = @elapsed @profile Core.eval(Main, :(using $last))
data, lidict = Profile.retrieve()
names(ip) = [string(fr.func) for fr in get(lidict, ip, Base.StackTraces.StackFrame[])]
function tally(data, names)
below = Dict{String,Int}(); inner = Dict{String,Int}(); n_all = 0; n_walk = 0; n_act = 0
start = 1; i = 3
while i <= length(data)
    if data[i] == 0 && data[i-1] == 0 && data[i-2] in 1:3
        frames = data[start:i-6]; tid = data[i-5]; sleeping = data[i-2] != 1
        start = i + 1; i += 3
        (tid == 1 && !sleeping && !isempty(frames)) || continue
        n_all += 1
        fl = String[]                                 # innermost first
        for ip in frames; append!(fl, names(ip)); end
        k = findfirst(==("jl_membership_dispatch_walk"), fl)
        any(f -> occursin("jl_activate_memberships", f), fl) && (n_act += 1)
        k === nothing && continue
        n_walk += 1
        b = k > 2 ? fl[k-2] * " <- " * fl[k-1] : (k > 1 ? fl[k-1] : "(self)")
        below[b] = get(below, b, 0) + 1
        inner[fl[1]] = get(inner, fl[1], 0) + 1
        continue
    end
    i += 1
end
return below, inner, n_all, n_walk, n_act
end
below, inner, n_all, n_walk, n_act = tally(data, names)
println("using $last: $(round(t, digits = 3)) s profiled; $n_all samples, activation $n_act, the walk $n_walk")
println("below the walk:"); for (k, v) in first(sort(collect(below), by = x -> -x[2]), 15); println("  ", lpad(v, 5), "  ", k); end
println("innermost:"); for (k, v) in first(sort(collect(inner), by = x -> -x[2]), 20); println("  ", lpad(v, 5), "  ", k); end
