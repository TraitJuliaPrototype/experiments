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
for (sig, body, sigto, to) in [
        ("(x::T, y::T)::T where {T}", "something(x, y)", "", "@assume something(x, y)::T"),
        ("(x::T)::Vector{T} where {T}", "map(identity, [x, x])", "", "map(identity, T[x, x])"),
        ("(x::T)::T where {T}", "max(x, x)", "(x::T)::T where {T<:Comparable}", "max(x, x)"),
        ("(v::Vector{T}, x::T)::Int where {T<:Comparable}", "count(==(x), v)", "", "count(isequal(x), v)"),
        ("(x::T)::Vector{T} where {T}", "copyto!([x, x], [x])", "", "copyto!(T[x, x], T[x])"),
        ("(x::T)::T where {T}", "first([x, x])", "", "first(T[x, x])"),
        ("(x::T, lo::T, hi::T)::T where {T<:Comparable}", "clamp(x, lo, hi)", "(x::T, lo::T, hi::T)::T where {T<:FloatLike}", "clamp(x, lo, hi)"),
        ("(x::T, y::T)::Bool where {T<:Comparable}", "x < y", "", "isless(x, y)"),
        ("(v::Vector{T}, x::T)::Bool where {T}", "any(==(x), v)", "", "any(isequal(x), v)"),
        ("(v::Vector{T})::T where {T}", "rand(v)", "", "@assume rand(v)::T"),
        ("(v::Vector{T})::Tuple{T,Int} where {T<:Comparable}", "findmax(v)", "", "@assume findmax(v)::Tuple{T,Int}"),
        ("(x::T)::Int where {T<:FloatLike}", "round(Int, x)", "", "@assume round(Int, x)::Int")]
    println("-- f", sig, " = ", body, "\n", said(fn(sig, body)), "\n   written  f", sigto == "" ? sig : sigto, " = ", to, ":  ", said(fn(sigto == "" ? sig : sigto, to)), "\n")
end
