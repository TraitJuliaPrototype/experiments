# uses.jl <package...>: what the packages' own methods use of Base, Core and the standard libraries that TraitBase does not
# hold: one row per name and kind, with the number of uses (a name at a line) and of modules
using TraitWorld
const TW = TraitWorld
mods = Module[]
for a in ARGS
    m = Main; for (k, p) in enumerate(split(a, '.')); m = k == 1 ? Base.require(Main, Symbol(p)) : getglobal(m, Symbol(p)); end
    push!(mods, m)
end
short(n) = replace(n, r"^(Base|Core)\." => "")
rows = Dict{String,Dict{Symbol,Vector{Tuple{Module,Int}}}}()
subs(m) = [v for n in names(m; all = true) if isdefined(m, n) for v in (getglobal(m, n),) if v isa Module && v !== m && parentmodule(v) === m]
for m in mods
    n = 0
    for u in TW.surface_uses(m)
        any(s -> u.method.module === s && s in mods, subs(m)) && continue      # counted with its own module
        n += 1
        push!(get!(get!(rows, short(u.name), Dict()), u.kind, []), (m, u.line))
    end
    println("MODULE\t", m, "\t", n)
end
for (name, kinds) in sort!(collect(rows); by = r -> (-length(unique(first.(reduce(vcat, values(r[2]))))), -sum(length, values(r[2]))))
    all_ = reduce(vcat, values(kinds))
    println("USE\t", name, "\t", length(unique(first.(all_))), "\t", length(all_), "\t", join(sort([string(k, " ", length(v)) for (k, v) in kinds]), ", "), "\t", join(unique(string.(nameof.(first.(all_)))), " "))
end
