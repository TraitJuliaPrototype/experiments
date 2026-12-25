# What Base does not declare and the port needed: the natural line, and the same line with an assumption in the place of Base's declaration (the proxy).
# In a session of serve.sh (q.sh), after live.jl.
const BASECALLS = [
    ("Vector{T}(x)", "x::AbstractVector{T}", "Vector{T}(x)", "Vector{T}"),
    ("Vector{Float64}(x)", "x::AbstractVector{T}", "Vector{Float64}(x)", "Vector{Float64}"),
    ("collect(x)", "x::AbstractVector{T}", "collect(x)", "Vector{T}"),
    ("copyto!(y, x)", "y::Vector{T}, x::AbstractVector{T}", "copyto!(y, x)", "Vector{T}"),
    ("copyto!(y, x), both vectors", "y::Vector{T}, x::Vector{T}", "copyto!(y, x)", "Vector{T}"),
    ("first(x)", "x::AbstractVector{T}", "first(x)", "T"),
    ("last(x)", "x::AbstractVector{T}", "last(x)", "T"),
    ("length(x)", "x::AbstractVector{T}", "length(x)", "Int"),
    ("x[i]", "x::AbstractVector{T}, i::Int", "x[i]", "T"),
    ("copy(x)", "x::Vector{T}", "copy(x)", "Vector{T}"),
    ("fill(x, 3)", "x::T", "fill(x, 3)", "Vector{T}"),
    ("similar(x)", "x::Vector{T}", "similar(x)", "Vector{T}"),
]
for (n, args, call, res) in BASECALLS
    for (what, body) in (("as written", call), ("assumed", "@assume $call::$res"))
        M = Core.eval(Main, Meta.parse("module X$(time_ns())\nusing TraitWorld\n@trait_module\nexport g\n(g($args)::$res) where {T} = $body\nend"))
        v = only(x for x in Base.invokelatest(B.check_bounds, M).verdicts if x.method.name === :g)
        println(rpad(n, 30), rpad(what, 12), v.verdict, isempty(v.faults) ? "" : string("  ", first(string(v.faults[1].what), 160)))
    end
end
for (n, l) in ("a comprehension over an open vector" => "g(x::AbstractVector{T}) where {T} = T[a for a in x]", "a loop over an open vector" => "g(x::AbstractVector{T}) where {T} = (n = 0; for a in x; n += 1; end; n)",
        "a loop over a vector" => "g(x::Vector{T}) where {T} = (n = 0; for a in x; n += 1; end; n)", "enumerate a vector" => "g(x::Vector{T}) where {T} = (n = 0; for (i, a) in enumerate(x); n += i; end; n)",
        "eachindex" => "g(x::AbstractVector{T}) where {T} = (n = 0; for i in eachindex(x); n += i; end; n)", "a loop over indices" => "g(x::AbstractVector{T}) where {T} = (y = Vector{T}(undef, length(x)); for i in 1:length(x); y[i] = x[i]; end; y)")
    M = Core.eval(Main, Meta.parse("module X$(time_ns())\nusing TraitWorld\n@trait_module\nexport g\n$l\nend"))
    v = only(x for x in Base.invokelatest(B.check_bounds, M).verdicts if x.method.name === :g)
    println(rpad(n, 42), v.verdict, isempty(v.faults) ? "" : string("  ", first(string(v.faults[1].what), 160)))
end
