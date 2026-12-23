# E-889: the order of every pair of methods of one function that meet and of which one names a set, one line each, to compare
# two builds.     count.jl <out file> <package>...
using TraitWorld
for p in ARGS[2:end]; Core.eval(Main, :(using $(Symbol(p)))); end
hasset(@nospecialize(t)) = ccall(:jl_has_open_set, Cint, (Any,), t) != 0
const byf = Dict{Any,Vector{Method}}()
for m in Base.MethodList(Core.methodtable); push!(get!(byf, Base.unwrap_unionall(m.sig).parameters[1], Method[]), m); end
name(m) = string(m.module, ".", m.name, " ", replace(string(Tuple{Base.unwrap_unionall(m.sig).parameters[2:end]...}), r"#+\d+" => "#"), " ", basename(string(m.file)), ":", m.line)
pairs_ = 0; lines = String[]; nm = 0; fs = 0
for (f, ms) in byf
    any(m -> hasset(m.sig), ms) || continue
    global fs += 1; global nm += count(m -> hasset(m.sig), ms)
    for i in eachindex(ms), j in i+1:length(ms)
        a, b = ms[i], ms[j]
        (hasset(a.sig) || hasset(b.sig)) || continue
        typeintersect(a.sig, b.sig) === Union{} && continue
        global pairs_ += 1
        x, y = name(a), name(b); r = Base.morespecific(a, b) ? "first" : Base.morespecific(b, a) ? "second" : "none"
        x > y && ((x, y) = (y, x); r = r == "first" ? "second" : r == "second" ? "first" : r)
        push!(lines, "$r | $x | $y")
    end
end
open(io -> foreach(l -> println(io, l), sort!(lines)), ARGS[1], "w")
println("count $(join(ARGS[2:end], " ")): functions with a method at a set $fs, such methods $nm, pairs that meet $pairs_, unordered $(count(startswith("none"), lines))")
