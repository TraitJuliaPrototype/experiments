# Part 2: the wordings of the two traits, each put into the first version of Groups by text. `variant(name, text)`; `STATE[name]`: the traits that state "one type" under S.
# `Hash` and `Ord` stand for the references' `Hashable` (§10.6, not built) and for Base's `Comparable`, whose wording cannot be changed here. Same members.
const MEMBERS = "Int, Float64, String, Bool, Char, Symbol, Date, Missing, Nothing"
hash_trait(second) = """
using Dates
export Hash
@trait Hash begin
    Base.isequal(a::Hash, b::$second)::Bool
    Base.hash(a::Hash, h::UInt)::UInt
end
""" * join(["@implement Hash $m\n" for m in split(MEMBERS, ", ")]) * "@implement Hash Base.Option{T} where {T<:Hash}\n"
ord_trait(name, second, members) = """
export $name
@trait $name begin
    Base.isless(a::$name, b::$second)::Bool
    Base.isequal(a::$name, b::$second)::Bool
end
""" * join(["@implement $name $m\n" for m in split(members, ", ")])
const NUMBERS = "Int, Float64, Bool"; const OTHERS = "String, Char, Symbol"
keyed(s) = replace(s, "where {T}" => "where {T<:Hash}", "where {K}" => "where {K<:Hash}", "where {K,V}" => "where {K<:Hash,V}", "struct Grouping{K}" => "struct Grouping{K<:Hash}", "end\nBase.length(g::Grouping)" => "end\nBase.length(g::Grouping)")
ordered(s, name = "Ord") = replace(s, "T<:Comparable" => "T<:$name")
at_head(s, t) = replace(s, "@trait_module\n" => "@trait_module\n" * t; count = 1)
# the sorting functions a second time, at numbers
function at_numbers(s)
    i = findfirst("\"The values of `v` in ascending", s)[1]; j = findfirst("# values and keys", s)[1]
    part = replace(s[i:j-1], "T<:Ord" => "T<:Real", "\"The" => "\"At numbers: the")
    return s[1:j-1] * part * s[j:end]
end
# the missing values outside the variable, in one signature: `T` is one type, and the column may have gaps (the result's type is then no more than a `Vector`)
gaps(s) = replace(s, "function sorted(v::Vector{T}; rev::Bool = false)::Vector{T} where" => "function sorted(v::Vector{<:Union{Missing,T}}; rev::Bool = false)::Vector where",
    "function order(v::Vector{T};" => "function order(v::Vector{<:Union{Missing,T}};", "function ranks(v::Vector{T})" => "function ranks(v::Vector{<:Union{Missing,T}})",
    "function topk(v::Vector{T}, k::Int)::Vector{T} where" => "function topk(v::Vector{<:Union{Missing,T}}, k::Int)::Vector where",
    "function extent(v::Vector{T})::Tuple{T,T} where" => "function extent(v::Vector{<:Union{Missing,T}})::Tuple where",
    "function locate(v::Vector{T}, x::T)" => "function locate(v::Vector{<:Union{Missing,T}}, x::Union{Missing,T})")
const VARIANT = Dict(
    "first" => identity,
    "gaps" => gaps,
    "hash_narrow" => s -> at_head(keyed(s), hash_trait("Self")),                 # isequal(a, b::Self)
    "hash_wide" => s -> at_head(keyed(s), hash_trait("Any")),                    # isequal(a, b)
    "ord_stated" => s -> at_head(ordered(s), ord_trait("Ord", "Self", "$NUMBERS, $OTHERS")),
    "ord_silent" => s -> at_head(ordered(s), ord_trait("Ord", "Self", "$NUMBERS, $OTHERS")),
    "ord_wide" => s -> at_head(ordered(s), ord_trait("Ord", "Any", "$NUMBERS, $OTHERS")),          # isless(a, b), at every member
    "ord_numbers" => s -> at_head(at_numbers(ordered(s)), ord_trait("Ord", "Self", OTHERS)))      # numbers by Julia's `Real`, whose `isless` takes any two; the trait for the others
# (a trait for the numbers, `isless(a::N, b::N)::Bool`, takes no member: "no method serves isless(a::N, b::N)::Bool at Int64", since Julia's method says `Real` and a member may be none;
# and rule 6 refuses `T <: Real` in a package's surface, "bounded by a type that is no trait". So this wording stands for a declaration that Base would have to make.)
const STATE = Dict("ord_stated" => [:Ord], "ord_numbers" => [:Ord])
# the script's own types: their owner declares them
const SCRIPT_MEMBERS = Dict("hash_narrow" => :Hash, "hash_wide" => :Hash)
