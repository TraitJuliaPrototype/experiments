# project: TraitWorld
# Gate (traits §14.1; E-1034): what an order, a sum or a test of a container's items owes is asked of the items as they are, where an item is of several
# types, or a tuple that holds one. Base's row states the result, and not what the items owe.
using TraitWorld
fails = 0; ok(c, what) = (c || (global fails += 1; println("WRONG ", what)); c)
const P = ""
# what the check says of a module of the lines: `nothing`, or its words
# (`f(x::T)::R where {T} = e` is no method in Julia's syntax: such a line is written out)
long(l) = occursin(r"^[a-z]\w*\(.*where.* = ", l) ? (i = findfirst(" = ", l); "function $(l[1:first(i)-1]); $(l[last(i)+1:end]); end") : l
n = 0
function load(body; pre = P)
    global n += 1; body = join(map(long, split(body, '\n')), '\n')
    try Core.eval(Main, Meta.parse("module P$n\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport f\n$pre$body\nend")); nothing
    catch e; while e isa LoadError; e = e.error; end; sprint(showerror, e) end
end
passes(body, what; kw...) = (e = load(body; kw...); ok(e === nothing, "$what is refused: $(something(e, ""))"))
refused(body, words, what; kw...) = (e = load(body; kw...); ok(e !== nothing && occursin(words, e), "$what: $(something(e, "passes"))"))
const TIS = "Tuple{T,Union{Int,String}}"
refused("f(v::Vector{$TIS})::Vector{$TIS} where {T<:Comparable} = sort(v)", "isless", "sort at tuples that hold an Int or a String")
refused("f(v::Vector{$TIS})::$TIS where {T<:Comparable} = maximum(v)", "isless", "maximum at them")
refused("f(v::Vector{T}, w::Vector{$TIS})::Int where {T<:Comparable} = searchsortedfirst(w, w[1])", "isless", "a search among them")
passes("f(v::Vector{Tuple{T,Union{Int,Missing}}})::Vector{Tuple{T,Union{Int,Missing}}} where {T<:Comparable} = sort(v)", "sort at tuples that hold an Int or `missing`, which are ordered")
passes("f(v::Vector{Tuple{T,Int}})::Vector{Tuple{T,Int}} where {T<:Comparable} = sort(v)", "sort at tuples of one type")
passes("f(v::Vector{T})::T where {T<:Comparable} = maximum(v)", "the greatest item")
# the run
ok(try sort(Tuple{Int,Union{Int,String}}[(1, 1), (1, "a")]); false catch e; e isa MethodError end, "the run raises")
println(fails == 0 ? "n456_items_of_several_types_are_asked: OK" : "n456_items_of_several_types_are_asked: FAILED: $fails"); fails == 0 || exit(1)
