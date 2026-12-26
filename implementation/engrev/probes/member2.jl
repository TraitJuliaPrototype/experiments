include("lib.jl")
try_(c) = (r = try repr(Base.invokelatest(include_string, Main, c)) catch e; "RAISES " * clean(first(replace(sprint(showerror, unwrap_(e)), r"\s+" => " "), 330)) end; println("    $c => ", r))
P = "export P1\nstruct P1{E}\n    a::Int\n    e::E\nend\nfunction Base.:(==)(p::P1{E}, q::P1{E})::Bool where {E}\n    return p.a == q.a\nend\n@implement Base.Equatable P1{E} where {E}\n"
for (i, (sig, ret, body, call)) in enumerate([("x::T", "Box1{T}", "Box1(x, 2)", "p"), ("x::T, v::Vector{T}", "Box1{T}", "Box1(x, 2)", "p, [p]"), ("x::T, u::Union{Nothing,T}", "Box1{T}", "Box1(x, 2)", "p, nothing"), ("x::T, f::Callable{Tuple{T},Int}", "Box1{T}", "Box1(x, 2)", "p, z -> 1"),
     ("x::T, f::Callable{Tuple{T},Int}", "Vector{T}", "T[x]", "p, z -> 1"), ("x::T, f::Callable{Tuple{T},Int}", "T", "x", "p, z -> 1"), ("x::T, f::Callable{Tuple{T},Int}", "Union{Nothing,T}", "f(x) > 0 ? x : nothing", "p, z -> 1"), ("x::Vector{T}, f::Callable{Tuple{T},Int}", "Vector{T}", "(f(x[1]); x)", "[p], z -> 1"), ("x::T, f::Callable{Tuple{T},T}", "T", "f(x)", "p, z -> z")])
    println("-- g($sig)::$ret")
    a = mod("A$i", "export Box1, g\nstruct Box1{T}\n    v::T\n    n::Int\nend\nfunction g($sig)::$ret where {T<:Base.Equatable}\n    return $body\nend\n"; n = 200)
    b = mod("B$i", P); d = mod("D$i", "using ..A$i, ..B$i\nexport h\nfunction h(a::Int)::Int\n    p = P1(a, 2.5)\n    g($call)\n    return 1\nend"; n = 300); d && try_("D$i.h(1)")
end
