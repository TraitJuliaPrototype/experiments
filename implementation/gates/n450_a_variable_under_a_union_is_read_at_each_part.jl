# project: TraitWorld
# Gate (traits §14.1; E-1034, finding 1310): a method's variable bounded by a union is read at each part of the union, and the method passes only if every
# reading does. At the union itself `g(v, x::T)` found one `T` for `Vector{Union{Int,Float64}}` and `Int`, which no call has.
#   - a call that only the union finds is refused, and the refusal names the part;
#   - what holds at each part passes, also where the union itself has no method (`Float64(v[1])`, `Vec(x, x)::Vec{T}`).
using TraitWorld
fails = 0; ok(c, what) = (c || (global fails += 1; println("WRONG ", what)); c)
const P = "struct M end\nstruct S end\nstruct Vec{T}; a::T; b::T; end\n"
# what the check says of a module of the lines: `nothing`, or its words
# (`f(x::T)::R where {T} = e` is no method in Julia's syntax: such a line is written out)
long(l) = occursin(r"^[a-z]\w*\(.*where.* = ", l) ? (i = findfirst(" = ", l); "function $(l[1:first(i)-1]); $(l[last(i)+1:end]); end") : l
n = 0
function load(body; pre = P)
    global n += 1; body = join(map(long, split(body, '\n')), '\n')
    try Core.eval(Main, Meta.parse("module P$n\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport f, g, h, M, S, Vec\n$pre$body\nend")); nothing
    catch e; while e isa LoadError; e = e.error; end; sprint(showerror, e) end
end
passes(body, what; kw...) = (e = load(body; kw...); ok(e === nothing, "$what is refused: $(something(e, ""))"))
refused(body, words, what; kw...) = (e = load(body; kw...); ok(e !== nothing && occursin(words, e), "$what: $(something(e, "passes"))"))
refused("g(v::Vector{T}, x::T)::Int where {T} = length(v)\nf(v::Vector{T})::Int where {T<:Union{Int,Float64}} = g(v, 1)", "at T = ", "a value of one part where the other's is asked")
refused("g(x::M)::M = x\nf(v::Vec{T})::M where {T<:Union{M,S}} = g(v.a)", "at T = ", "a method for one part only")
refused("f(v::Vector{<:Union{Int,String}})::Int = v[1] + 1", "String", "a family over a union")
passes("g(x::M)::M = x\ng(x::S)::S = x\nfunction f(v::Vec{T})::T where {T<:Union{M,S}}; g(v.a); end", "a method at each part")
passes("function f(x::T)::Vec{T} where {T<:Union{M,S}}; Vec(x, x); end", "a struct at each part")
passes("f(v::Vector{<:Union{Int,Float64}})::Float64 = Float64(v[1])\ng(v::Vector{T}, w::Vector{Q})::Float64 where {T<:Union{Int,Float64},Q<:Union{Int,Float64}} = v[1] + 1.0 * w[1]", "numbers of two kinds")
passes("struct W{T<:Union{M,S}}; a::T; end\nexport W\ng(w::W{M})::M = w.a\ng(w::W{S})::M = M()\nf(w::W{T})::M where {T} = g(w)", "the bound of a struct's parameter")
refused("struct W{T<:Union{M,S}}; a::T; end\nexport W\ng(w::W{M})::M = w.a\nf(w::W{T})::M where {T} = g(w)", "S", "the bound of a struct's parameter, one part without a method")
println(fails == 0 ? "n450_a_variable_under_a_union_is_read_at_each_part: OK" : "n450_a_variable_under_a_union_is_read_at_each_part: FAILED: $fails"); fails == 0 || exit(1)
