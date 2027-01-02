# The columns of a script, and each function of Groups called at each. Read by plain.jl (v1.13.2's own functions, the judge) and by table.jl (the build).
# `const PLAIN = true|false` is set by the reader. A column is written as a script's author would have it; where v1.13.2 has no such type, it has the values that a
# script there would hold: `Union{Missing,Float64}` for `Option{Float64}`, the same struct for `OneOf`, an abstract type for a trait and its boxes.
using Dates
struct OneOf{U}; held::U; end        # the script's own (or a package's): a union held in one type
Base.isequal(a::OneOf, b::OneOf) = isequal(a.held, b.held)
Base.hash(a::OneOf, h::UInt) = hash(a.held, h)
Base.isless(a::OneOf{U}, b::OneOf{U}) where {U} = isless(a.held, b.held)
const ID = OneOf{Union{Int,String}}
if PLAIN
    abstract type Shape end
    struct Circle <: Shape; r::Float64; end
    struct Square <: Shape; a::Float64; end
    opt(v) = Union{Missing,Float64}[v...]; boxes(v) = Shape[v...]; numbers(v) = Real[v...]
else
    @eval module Shapes
    using TraitWorld
    @trait_module
    export Shape, Circle, Square, area
    @trait Shape begin area(s::Shape)::Float64 end
    struct Circle <: Shape; r::Float64; end
    struct Square <: Shape; a::Float64; end
    area(c::Circle) = 3.0 * c.r^2
    area(s::Square) = s.a^2
    @implement Shape Circle; @implement Shape Square
    end
    using .Shapes
    opt(v) = Base.Option{Float64}[v...]; boxes(v) = Dynamic{Shape}[v...]; numbers(v) = Dynamic{Base.Comparable}[v...]
end
# name => (the column, a value to look for, the same values sorted or `nothing`)
const COLUMNS = [
    "Int" => [3, 1, 2, 3, 1],
    "Float64" => [2.5, 1.0, NaN, 2.5, -0.0],
    "String" => ["b", "a", "c", "b"],
    "Date" => [Date(2026, 3, 1), Date(2025, 1, 1), Date(2026, 3, 1)],
    "Union{Missing,Float64}" => [2.5, missing, 1.0, 2.5, missing],                    # `[2.5, missing]` in a script, or a CSV column with a gap
    "Union{Nothing,Int}" => [3, nothing, 1, 3],                                        # what `indexin`, `findfirst.(…)`, `tryparse.(Int, …)` give
    "Union{Int,Float64}" => Union{Int,Float64}[3, 1.5, 2, 3, 3.0],                      # CSV's or a JSON's numbers; `[3, 1.5]` is a `Vector{Float64}`
    "Union{Float32,Float64}" => Union{Float32,Float64}[3f0, 1.5, 2f0, 3.0],            # two measurements' columns put into one (added after the first run, for `mean`)
    "Union{Int,String}" => Union{Int,String}[3, "a", 2, "a"],                           # ids
    "Real" => Real[3, 1.5, 2, 3],                                                      # `[x isa Int ? x : x / 2 for x in …]`
    "Any, one type" => Any[3, 1, 2, 3],                                                # a comprehension whose type Julia did not find
    "Any, two numbers" => Any[3, 1.5, 2, 3],
    "Any, mixed" => Any[3, "a", 2, "a"],                                               # `[3, "a"]` in a script
    "Option{Float64}" => opt([2.5, missing, 1.0, 2.5]),
    "OneOf{Union{Int,String}}" => ID[ID(3), ID("a"), ID(2), ID("a")],
    "boxes of Shape" => boxes([Circle(1.0), Square(2.0), Circle(1.0)]),
    "boxes of Comparable" => numbers([3, 1.5, 2, 3]),                                  # v1.13.2: a `Vector{Real}`
]
# a function, by name => the call at a column `v`; `beside` is a second column of numbers of the same length
beside(v) = collect(1.0:length(v))
const CALLS = ["sorted", "order", "ranks", "topk", "extent", "locate", "distinct", "counts", "grouped", "bykey", "bykey, values", "innerjoin", "mean"]
presorted(v) = try sort(v) catch; v end         # the sorted column that a script has; where none can be made, the column as it is
function call(G, f, v)
    f == "sorted" ? (G.sorted, (v,)) : f == "order" ? (G.order, (v,)) : f == "ranks" ? (G.ranks, (v,)) : f == "topk" ? (G.topk, (v, 2)) :
    f == "extent" ? (G.extent, (v,)) : f == "locate" ? (G.locate, (presorted(v), v[1])) : f == "distinct" ? (G.distinct, (v,)) : f == "counts" ? (G.counts, (v,)) :
    f == "grouped" ? (G.grouped, (v,)) : f == "bykey" ? (G.bykey, (v, beside(v))) : f == "bykey, values" ? (G.bykey, (fill(1, length(v)), v)) :
    f == "innerjoin" ? (G.innerjoin, (v, v[1:2])) : f == "mean" ? (G.mean, (v,)) : error(f)
end
# a value in words, the same on both sides: what an `Option`, a `OneOf` or a box holds, and no container's element type
say(x) = x isa AbstractVector ? "[" * join(map(say, x), ", ") * "]" : x isa AbstractDict ? "{" * join(sort!([say(k) * " => " * say(v) for (k, v) in x]), ", ") * "}" :
    x isa Tuple ? "(" * join(map(say, x), ", ") * ")" : x isa OneOf ? say(x.held) : ismissing(x) ? "missing" : !PLAIN && x isa Base.Option ? say(x[]) :
    !PLAIN && x isa Dynamic ? say(getfield(x, :object)) : nameof(typeof(x)) in (:Circle, :Square) ? string(nameof(typeof(x)), "(", getfield(x, 1), ")") :
    hasfield(typeof(x), :rows) && hasfield(typeof(x), :keys) ? say(x.keys) * " " * say(x.rows) : repr(x)
function outcome(f, args)
    try "value\t" * say(Base.invokelatest(f, args...)) catch e
        "raises\t" * string(nameof(typeof(e))) * ": " * first(replace(sprint(showerror, e), r"\s+" => " "), 160)
    end
end
