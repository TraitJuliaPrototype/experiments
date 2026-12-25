# ways to write `takepresent` (the present cells of the rows `idx`, as a column without gaps): what the check says, and the time for 10^6 rows
using TraitWorld, TraitTables
const WAYS = [
 "cast" => "function tp(c::Column, idx::Vector{Int})\nT = Base.nonmissingtype(eltype(c)); v = Vector{T}(undef, length(idx))\nfor k in eachindex(idx); v[k] = cell(c, idx[k])::T; end\nreturn v\nend",
 "barrier" => "function put!!(v::Vector{T}, c::Column, idx::Vector{Int})::Vector{T} where {T}\nfor k in eachindex(idx); v[k] = cell(c, idx[k])::T; end\nreturn v\nend\ntp(c::Column, idx::Vector{Int}) = put!!(Vector{Base.nonmissingtype(eltype(c))}(undef, length(idx)), c, idx)",
 "typearg" => "function put!!(::Type{T}, c::Column, idx::Vector{Int})::Vector{T} where {T}\nv = Vector{T}(undef, length(idx))\nfor k in eachindex(idx); v[k] = cell(c, idx[k])::T; end\nreturn v\nend\ntp(c::Column, idx::Vector{Int}) = put!!(Base.nonmissingtype(eltype(c)), c, idx)",
 "collect" => "tp(c::Column, idx::Vector{Int}) = collect(skipmissing(take(c, idx)))",
 "generator" => "tp(c::Column, idx::Vector{Int}) = collect(skipmissing(cell(c, i) for i in idx))",
 "comprehension" => "tp(c::Column, idx::Vector{Int}) = Base.nonmissingtype(eltype(c))[cell(c, i) for i in idx]",
 "something" => "tp(c::Column, idx::Vector{Int}) = [(x = cell(c, i); x === missing ? error(\"a gap\") : x) for i in idx]",
 "disallow" => "tp(c::Column, idx::Vector{Int}) = disallowmissing(take(c, idx))\ndisallowmissing(v) = convert(Vector{Base.nonmissingtype(eltype(v))}, v)"]
const n = 10^6
const COL = Union{Missing,Float64}[i % 20 == 0 ? missing : i / 3 for i in 1:n]; const IDX = [i for i in 1:n if i % 20 != 0]
for (w, body) in WAYS
    M = Symbol(:W_, w)
    said = try
        Base.with_logger(Base.CoreLogging.NullLogger()) do; include_string(Main, "module $M\nusing TraitWorld\nusing TraitTables: Column\nusing TraitTables.TableCore: cell, take\n@warn_not_fully_typed @trait_module\npublic all_of\n$body\nall_of(cols::Vector{Column}, idx::Vector{Int})::Vector{Column} = Column[tp(c, idx) for c in cols]\nend"); end
        r = Base.invokelatest(check_bounds, getglobal(Main, M)); join(unique(string(v.method.name, ": ", v.verdict, isempty(v.faults) ? "" : " " * first(string(v.faults[1].what), 160)) for v in r.verdicts), " | ")
    catch e; "ERROR " * first(sprint(showerror, e isa LoadError ? e.error : e), 300) end
    f = Base.invokelatest(getglobal, getglobal(Main, M), :tp)
    v = Base.invokelatest(f, COL, IDX); t = minimum(@elapsed(Base.invokelatest(f, COL, IDX)) for _ in 1:9)
    println("WAY\t", w, "\t", round(1000t; digits = 2), " ms\t", typeof(v), "\t", said)
end
