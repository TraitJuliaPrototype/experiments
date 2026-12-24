# first-profile.jl : where the program's first run spends its time: samples by the function of TraitWorld or the compiler nearest the program (inclusive).
using Lab, Profile
Profile.init(n = 10^7, delay = 0.01)
warn = Ref(0)
@profile report(TEXT)
data = Profile.retrieve()[1]; lidict = Profile.getdict(data)
incl = Dict{String,Int}(); n = 0; seen = Set{String}(); global n
for ip in data
    if ip == 0; (isempty(seen) || (global n += 1; for s in seen; incl[s] = get(incl, s, 0) + 1; end; empty!(seen))); continue; end
    for f in get(lidict, ip, [])
        p = string(f.file); (occursin("TraitWorld", p) || occursin("chk1-snap", p) || occursin("/comp/typed", p) || occursin("Compiler", p)) || continue
        push!(seen, string(f.func, " ", basename(p), ":", f.line))
    end
end
println("samples ", n)
for (k, v) in first(sort!(collect(incl); by = last, rev = true), 70); println(rpad(v, 7), k); end
