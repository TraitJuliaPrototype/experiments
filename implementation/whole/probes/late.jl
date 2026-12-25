# criterion 4, from ../../comp/late.jl: which compiled instances of the three packages end when a later package is loaded, and what the program's
# second run compiles again.   ORDER="A B …" TRACE=<file> julia --trace-compile=<file> late.jl <late package…>
const ORDER = split(get(ENV, "ORDER", "TraitTables TraitCSV TraitMakie")); const LATE = Symbol.(ARGS); const OWN = [:TraitTables, :TraitCSV, :TraitMakie]
for p in ORDER; Core.eval(Main, :(import $(Symbol(p)))); end
mod(m) = nameof(Base.moduleroot(m.module))
short(x, n = 170) = first(replace(string(x), "TraitWorld." => "", r"\s+" => " "), n)
"Every cached instance of Julia's own inference (no owner), with whether it holds."
function instances()
    out = IdDict{Core.CodeInstance,Bool}()
    Base.visit(Core.methodtable) do m
        m isa Method || return
        for mi in Base.specializations(m)
            mi isa Core.MethodInstance && isdefined(mi, :cache) || continue
            ci = mi.cache
            while true
                ci.owner === nothing && (out[ci] = ci.max_world == typemax(UInt))
                isdefined(ci, :next) || break
                ci = ci.next
            end
        end
    end
    return out
end
owner(ci) = (m = Base.Compiler.get_ci_mi(ci).def; m isa Method ? mod(m) : :other)
own(ci) = owner(ci) in OWN
function main()
    c = instances(); o = [ci for ci in keys(c) if own(ci)]
    println("LOADED\t", join(ORDER, " "), "\town instances ", length(o), ", dead after loading ", count(ci -> !c[ci], o), "\tall ", length(c), ", dead ", count(!, values(c)))
    go() = Base.invokelatest(program)
    lines() = (Libc.flush_cstdio(); f = get(ENV, "TRACE", ""); isfile(f) ? length(readlines(f)) : 0)
    n0 = lines(); t = time(); a = go(); t1 = time() - t; n1 = lines()
    println("FIRST\tthe program's first run ", round(t1; digits = 3), " s, compiled ", n1 - n0); go()
    live = [ci for (ci, ok) in instances() if ok]
    for l in LATE
        have = [ci for ci in live if ci.max_world == typemax(UInt)]
        log = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1); t = time()
        Core.eval(Main, :(import $l)); t = time() - t; ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
        ended = [ci for ci in have if ci.max_world != typemax(UInt)]; mine = filter(own, ended)
        n2 = lines(); s = time(); b = go(); s = time() - s; n3 = lines()
        println("LATE\t", l, "\tload ", round(t; digits = 2), " s\tended own ", length(mine), " of ", count(own, have), ", other ", length(ended) - length(mine), " of ", length(have) - count(own, have),
                "\tthe program again: compiled ", n3 - n2, ", ", round(s; digits = 3), " s, ", a == b ? "same output" : "OTHER OUTPUT")
        for (k, v) in sort!(collect(tally(owner, ended)); by = last, rev = true); println("   of\t", v, "\t", k); end
        for x in first(sort!([short(Base.Compiler.get_ci_mi(ci).specTypes) for ci in mine]), 12); println("   own\t", x); end
        causes(copy(log)); empty!(log)
        n3 > n2 && for x in first(readlines(ENV["TRACE"])[n2+1:n3], 12); println("   again\t", short(x, 220)); end
    end
end
tally(f, xs) = (d = Dict{Any,Int}(); for x in xs; k = f(x); d[k] = get(d, k, 0) + 1; end; d)
# the log: chains of (instance, depth), closed by their cause
function causes(log)
    d = Dict{String,Vector{Int}}(); n = m = 0; i = 1
    while i <= length(log)
        x = log[i]
        mi = x isa Core.CodeInstance ? Base.Compiler.get_ci_mi(x) : x
        if mi isa Core.MethodInstance && i < length(log) && log[i+1] isa Int32
            n += 1; mi.def isa Method && mod(mi.def) in OWN && (m += 1); i += 2
        elseif x isa String
            c = string(x, " <- ", i > 1 ? short(log[i-1], 230) : ""); v = get!(d, c, [0, 0]); v[1] += n; v[2] += m; n = m = 0; i += 1
        else; i += 1; end
    end
    n > 0 && (d["no cause named"] = [n, m])
    for (c, v) in first(sort!(collect(d); by = x -> -(10000x[2][2] + x[2][1])), 8); v[1] > 0 && println("   cause\t", v[1], " (own ", v[2], ")\t", c); end
end
const FILE = joinpath(ENV["WORK"], "visit1.csv"); const PNG = joinpath(ENV["TMPDIR"], "late$(getpid()).png")
"What a user does first: a table read, shown and described, its rows without gaps, a histogram and points, saved."
function program()
    t = TraitCSV.read(FILE); d = TraitTables.dropmissing(t, :conc)
    s = string(sprint(show, MIME"text/plain"(), t), TraitTables.summary_text(t), sprint(show, MIME"text/plain"(), d))
    h = TraitMakie.hist(d.conc::Vector{Float64}; bins = 30); TraitMakie.save(PNG, h); a = hash(read(PNG))
    f = TraitMakie.scatter(Float64.(d.hour::Vector{Int}), d.conc::Vector{Float64}); TraitMakie.save(PNG, f)
    return (s, a, hash(read(PNG)))
end
main(); rm(PNG; force = true)
