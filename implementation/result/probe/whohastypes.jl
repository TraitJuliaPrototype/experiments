# Which traits have a type for a member, so that a loop over a container of them tests each element (finding 1282): the library's and the packages' named.
#     julia --project=<TraitWorld or work> whohastypes.jl [packages]
using TraitWorld; for p in ARGS; Core.eval(Main, Meta.parse("using $p")); end
module Control; using TraitWorld; @trait_module; @trait Ty begin; end; @implement Ty Type{Int}; end
seen = Base.IdSet{Any}()
walk(m, done = Base.IdSet{Module}()) = m in done || (push!(done, m); for n in names(m; all = true); isdefined(m, n) || continue; x = try getglobal(m, n) catch; continue end
    x isa Module && parentmodule(x) === m && walk(x, done); t = Base.unwrap_unionall(x); t isa DataType && isdefined(t.name, :operations) && push!(seen, t.name); end)
foreach(walk, values(Base.loaded_modules)); walk(Main)
has = [string(X.module, ".", X.name) for X in seen if typeintersect(X.wrapper, Type) !== Union{}]
println(length(seen), " traits; with a type for a member: ", join(sort!(has), ", "))
