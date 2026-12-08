# W-191: which forms of a column known only as a column does the closed check resolve? Each probe is a
# function of a CSV file's columns (Vector{AbstractVector} or Vector{Column}), checked with fully_typed.
#     julia --project=forks/env_forks forms.jl
using TraitWorld, Tables, DataFrames
using Tables.ColumnCore: Column, nrows, cell
const C = Tables.ColumnCore
mkcols() = Column[[1, 2], [1.0, 2.0], ["a", "b"]]                         # the members the program uses
p_abstract(v::Vector{AbstractVector}) = length(v[1])                     # a column as AbstractVector
p_assert(v::Vector{AbstractVector}) = length(v[1]::Column)              # asserted to the trait
p_column(v::Vector{Column}) = length(v[1])                              # a place typed by the trait
p_nrows(v::Vector{Column}) = nrows(v[1])                                 # an operation
p_getindex(v::Vector{Column}) = string(v[1][1])                          # a plain call, then its result
_barrier(c) = sum(length, (c, c))
p_barrier(v::Vector{Column}) = _barrier(v[1])                            # an untyped barrier
_wbarrier(c::Column) = length(unwrap(c))
p_wrapper(v::Vector{Column}) = _wbarrier(compiled_for(v[1]))             # the wrapper into a barrier
p_eltype(v::Vector{Column}) = eltype(v[1]) === Int                       # eltype at the trait
p_closure(v::Vector{Column}) = (c = v[1]; f = i -> cell(c, i); f(1) isa Int)
function main(args::Vector{String})
    v = mkcols()
    println(Core.stdout, p_column(v), p_nrows(v), p_getindex(v), p_barrier(v), p_wrapper(v), p_eltype(v), p_closure(v))
    w = AbstractVector[[1, 2], [1.0, 2.0]]
    println(Core.stdout, p_abstract(w), p_assert(w))
    return 0
end
for (f, A) in ((p_abstract, Vector{AbstractVector}), (p_assert, Vector{AbstractVector}), (p_column, Vector{Column}),
               (p_nrows, Vector{Column}), (p_getindex, Vector{Column}), (p_barrier, Vector{Column}),
               (p_wrapper, Vector{Column}), (p_eltype, Vector{Column}), (p_closure, Vector{Column}), (main, Vector{String}))
    r = fully_typed(f, (A,))
    println(rpad(string(f), 12), " sites ", length(r.sites), " session ", length(r.session_sites),
            isempty(r.sites) ? "" : "  first: " * r.sites[1].call * " | " * last(r.sites[1].cause))
end
exit(0)
