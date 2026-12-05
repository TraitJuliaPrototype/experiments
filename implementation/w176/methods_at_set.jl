using CSV, DataFrames
const TC = CSV.ColumnParsers.TextColumn
const sets = Set{Core.TypeName}()
for X0 in (CSV.ColumnParsers.TextColumn, CSV.ColumnParsers.Column, (isdefined(CSV.ColumnParsers, :Column) ? supertype(CSV.ColumnParsers.Column) : Any))
local X = X0
    while X !== Any && X !== Union{}
        push!(sets, Base.unwrap_unionall(X).name); X = supertype(X)
    end
end
println("the chain: ", [string(n.name) for n in sets])
function mentions(@nospecialize(t), seen = IdSet{Any}())
    t in seen && return false; push!(seen, t)
    t isa UnionAll && return mentions(t.var.ub, seen) || mentions(t.body, seen)
    t isa Union && return mentions(t.a, seen) || mentions(t.b, seen)
    t isa TypeVar && return mentions(t.ub, seen)
    t isa DataType || return false
    t.name in sets && return true
    any(p -> mentions(p, seen), t.parameters)
end
byf = Dict{String,Int}()
Base.visit(Core.methodtable) do m
    if mentions(m.sig)
        f = Base.unwrap_unionall(m.sig).parameters[1]
        k = string(isdefined(f, :instance) ? parentmodule(f.instance) : m.module)
        byf[k] = get(byf, k, 0) + 1
    end
end
println(sum(values(byf)), " methods; by the function's module: ", sort(collect(byf), by = x -> -x[2]))
