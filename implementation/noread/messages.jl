# What a user of a first package reads: the most frequent refusals that are new with this stage (gens.py, lost.py), each a package of one function; then the line it names,
# written as the message says: does it pass?     $J --project=$LIB messages.jl > logs/messages.log
using TraitWorld
const N = Ref(0)
function said(t)
    n = "MyPackage$(N[] += 1)"
    try
        include_string(Main, "module $n\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport f\n$t\nend", "$n.jl"); "passes"
    catch e
        while e isa LoadError; e = e.error; end
        sprint(showerror, e)
    end
end
fn(sig, body) = "function f$sig\n    return $body\nend"
# (by their number among the random groups that lost a right program, then three of every.jl's and lost.py's)
for (sig, body, sigto, to) in [
        ("(x::T, y::Union{Nothing,T})::T where {T}", "something(y, x)", "", "y === nothing ? x : y"),
        ("(v::Vector{T})::T where {T<:Arithmetic}", "sum(v)", "", "foldl(+, v)"),
        ("(v::Vector{T}, x::T)::Int where {T<:Comparable}", "count(==(x), v)", "", "count(isequal(x), v)"),
        ("(v::Vector{T})::Vector{T} where {T}", "sort(v)", "(v::Vector{T})::Vector{T} where {T<:Comparable}", "sort(v)"),
        ("(v::Vector{T})::T where {T<:IntegerLike}", "prod(v)", "", "foldl(*, v)"),
        ("(x::T, v::Vector{T})::Vector{T} where {T}", "copyto!([x, x], v)", "", "copyto!(T[x, x], v)"),
        ("(v::Vector{T}, y::Union{Nothing,T})::T where {T}", "y", "", "y === nothing ? v[1] : y"),
        ("(x::T, y::T)::Bool where {T<:Comparable}", "x < y", "", "isless(x, y)"),
        ("(x::T, y::T)::Vector{T} where {T}", "push!([x], y)", "", "push!(T[x], y)"),
        ("(v::Vector{T})::Vector{T} where {T<:Arithmetic}", "cumsum(v)", "", "accumulate(+, v)"),
        ("(x::T, lo::T, hi::T)::T where {T<:Comparable}", "clamp(x, lo, hi)", "(x::T, lo::T, hi::T)::T where {T<:FloatLike}", "clamp(x, lo, hi)"),
        ("(v::Vector{T}, i::Int, x::T)::T where {T}", "splice!(v, i, x)", "", "(y = v[i]; v[i] = x; y)"),
        ("(x::T)::T where {T}", "copy(x)", "", "@assume copy(x)::T")]
    println("-- f", sig, " = ", body, "\n", said(fn(sig, body)), "\n   written  f", sigto == "" ? sig : sigto, " = ", to, ":  ", said(fn(sigto == "" ? sig : sigto, to)), "\n")
end
