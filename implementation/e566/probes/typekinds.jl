# W-191: a trait over type values (traits §3.1, "A type value is a member only by its own membership"): does the
# closed check split a call at a value known only by such a trait over the type values the program passes?
#     julia --project=forks/env_forks typekinds.jl
using TraitWorld
module K
using TraitWorld
@trait_module
export CellKind, kindname
@trait CellKind begin
    kindname(k::CellKind)::String
end
@implement CellKind Type{Int64} begin
    kindname(k) = "Int64"
end
@implement CellKind Type{Float64} begin
    kindname(k) = "Float64"
end
@implement CellKind Type{String} begin
    kindname(k) = "String"
end
end
using .K
mk(::Type{T}, n::Int) where {T} = Vector{T}(undef, n)
p_op(ks::Vector{CellKind}) = kindname(ks[1])                        # an operation at a type value
p_alloc(ks::Vector{CellKind}) = length(mk(ks[1], 3))                # a plain call chosen by the type value
_fill(::Type{T}, n) where {T} = T === String ? fill("", n) : zeros(T, n)
p_fill(ks::Vector{CellKind}) = sum(length, (_fill(ks[2], 2),))
function main(args::Vector{String})
    ks = CellKind[Int64, Float64, String]
    println(Core.stdout, p_op(ks), " ", p_alloc(ks), " ", p_fill(ks))
    return 0
end
@show Int64 isa CellKind  (CellKind[Int64, String])
for (f, A) in ((p_op, Vector{CellKind}), (p_alloc, Vector{CellKind}), (p_fill, Vector{CellKind}), (main, Vector{String}))
    r = fully_typed(f, (A,))
    println(rpad(string(f), 10), " sites ", length(r.sites), " session ", length(r.session_sites),
            isempty(r.sites) ? "" : "  first: " * r.sites[1].call * " | " * last(r.sites[1].cause))
end
main(String[])
exit(0)
