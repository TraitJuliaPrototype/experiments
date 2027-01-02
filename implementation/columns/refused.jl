# The programs with no number bound that S and O refuse at their definition: what each gives at a column of two types, on v1.13.2, and on the build with the text as it is.
#   [PLAINRUN=1] one.sh refused.jl
const LINES = readlines(joinpath(@__DIR__, "..", "noread", "programs.txt"))
const NS = (7, 8, 39, 215, 254, 271, 272, 273, 278, 288, 289, 316, 336, 338, 347, 462, 507)
const PAIRS = ((1, "a", 2, "a"), (1, 2.5, 2, 1), (1.5, missing, 2.5, 1.5))
value(@nospecialize T) = T <: Vector ? T(undef, 0) : nothing
function arg(@nospecialize(P), k, U, vals)          # an argument of the signature's shape, its `T` at the union U
    P === :T && return vals[1]
    P === :V && return U[vals...]
    P === :D && return Dict{U,U}(vals[1] => vals[2], vals[2] => vals[3])
    P === :B && return Base.invokelatest(getfield(Main, Symbol("P", k)).Stk{U}, U[vals...])
end
const SHAPES = Dict(7 => [:D], 8 => [:D], 39 => [:V], 215 => [:D], 316 => [:V], 336 => [:V, :T, :T], 338 => [:V], 347 => [:B], 462 => [:V, :T], 507 => [:T, :V])
for k in NS
    t = replace(unescape_string(LINES[k]), r"@trait Shape begin.*?\nend\n"s => "", "export Shape, area\n" => "", "{T<:Base.Equatable}" => "{T}")
    include_string(Main, "module P$k\n$t\nend", "P$k.jl")
    out = String[]
    for vals in PAIRS
        U = Union{map(typeof, vals)...}; args = [arg(s, k, U, vals) for s in get(SHAPES, k, [:V, :V])]
        push!(out, try string("right ", typeof(Base.invokelatest(getfield(Main, Symbol("P", k)).f, args...))) catch e; "RAISES " * first(sprint(showerror, e), 110) end)
    end
    println(k, "\t", join(out, "\t"))
end
