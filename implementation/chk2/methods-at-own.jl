# methods-at-own.jl <1 to 6> <first|last> : a fully typed module adds a method of one of Julia's undeclared functions at Julia's container of its own type, loaded before or
# after the checked module W1 that calls the function at `Vector{K}`; W1's verdicts, and its calls at the type (README, finding 704)
using TraitWorld
const B = TraitWorld.Bounds
W = """module W1
using TraitWorld
@enforce_fully_typed @trait_module
export walk, some, first1, tot
function walk(v::Vector{K})::Int where {K}
    n = 0
    y = iterate(v)
    while y !== nothing
        n += 1
        y = iterate(v, y[2])
    end
    return n
end
some(v::Vector{K}) where {K} = any(x -> x === x, v)
first1(v::Vector{K}) where {K} = v[1]
function len(v::Vector{K})::Int where {K}; return length(v); end
function tot(v::Vector{T})::T where {T <: FloatLike}; return sum(v); end
function so(v::Vector{T})::Vector{T} where {T <: FloatLike}; return sort(v); end
end"""
const FIRST = ARGS[2] == "first"
FIRST || include_string(Main, W)
say(l) = Base.invokelatest(say_, l)
say_(l) = (r = Base.invokelatest(check_bounds, getglobal(Main, :W1)); println("== ", l, "  ", join([string(v.method.name, ":", v.verdict, "/", length(v.residuals), "/", v.rt) for v in r.verdicts], "  ")); for v in r.verdicts, f in first(v.faults, 2); println("     ", v.method.name, " ", f.kind, " ", first(replace(string(f.what), "\n" => " "), 260)); end)
FIRST || say("alone")
mods = ["wrong iterate" => ("L1", "Base.iterate(v::Vector{My})::String = \"no pair\""),
 "right iterate" => ("L2", "Base.iterate(v::Vector{My})::Union{Nothing, Tuple{My, Int}} = isempty(v) ? nothing : (v[1], 2)"),
 "wrong length" => ("L3", "Base.length(v::Vector{My})::String = \"a\""),
 "wrong getindex" => ("L4", "Base.getindex(v::Vector{My}, i::Int)::Int = i"),
 "wrong sort" => ("L5", "Base.sort(v::Vector{My})::Int = 1"),
 "wrong any" => ("L6", "Base.any(f::Callable{Tuple{My}, Bool}, v::Vector{My})::String = \"a\"")]
for (l, (n, m)) in mods[parse(Int, ARGS[1]):parse(Int, ARGS[1])]
    s = "module $n\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport My\nstruct My <: Real; x::Float64; end\n$m\nend"
    r = try include_string(Main, s); "accepted" catch e; "REFUSED " * first(replace(sprint(showerror, e isa LoadError ? e.error : e), "\n" => " "), 420) end
    println("-- ", l, ": ", r); (FIRST && (r = try include_string(Main, W); "accepted" catch e; "REFUSED" end; println("-- then W1: ", r))); say("after " * n)
end
let n = mods[parse(Int, ARGS[1])][2][1], My = Base.invokelatest(getglobal, Base.invokelatest(getglobal, Main, Symbol(n)), :My), v = Base.invokelatest(() -> [Base.invokelatest(My, 1.0)])
    for f in (:walk, :some, :first1, :tot); println("RUN ", f, " ", try repr(Base.invokelatest(Base.invokelatest(getglobal, W1, f), v)) catch e; "raises " * first(replace(sprint(showerror, e), "\n" => " "), 130) end); end
end
