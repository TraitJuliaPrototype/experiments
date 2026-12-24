# finding 662: a function known by `All{Function, Callable{A, S}}`, called at each number of arguments, in a session in `@enforce_fully_typed`
for n in 0:8, (k, Z) in ("fn" => "All{Function, Callable{Tuple{$(join(fill("Int", n), ", "))}, Int}}", "two" => "All{Callable{Tuple{$(join(fill("Int", n), ", "))}, Int}, Callable{Tuple{$(join(fill("String", n + 1), ", "))}, Int}}")
    as = join(("x" for i in 1:n), ", ")
    k == "two" || c("n:$k/$n", :pass, "export g\n@noinline g(f::$Z, x::Int)::Int = f($as)", "g((a...) -> length(a), 1)", "g((a...) -> 1, 2)")
    k == "two" && c("n:$k/$n", :pass, "export g\ngs(a::Int...)::Int = 1\ngs(a::String...)::Int = 2\n@noinline g(f::$Z, x::Int)::Int = f($as)", "g((a...) -> length(a), 1)")
end
c("w:arity", :refuse, "export g\n@noinline g(f::All{Function, Callable{Tuple{Int}, Int}}, x::Int)::Int = f(x, x)", "g(x -> x, 1)")
c("w:arg", :refuse, "export g\n@noinline g(f::All{Function, Callable{Tuple{Int}, Int}}, x::String)::Int = f(x)", "g(x -> 1, \"a\")")
c("w:result", :refuse, "export g\n@noinline g(f::All{Function, Callable{Tuple{Int}, Int}}, x::Int)::String = f(x)", "g(x -> 1, 1)")
c("r:get", :pass, "export g\ng(f::All{Function, Callable{Tuple{}, V}}, m::Dict{K, V}, k::K)::V where {K, V} = haskey(m, k) ? m[k] : (v = f(); m[k] = v; v)", "g(() -> 1, Dict(1 => 1), 2)")
# finding 710: an operation at another package's member type has the contract's result and Julia's, the narrower (`iterate`'s contract states no type of
# the state). `B`: the bound of the type's variable; a union is checked at each of its parts
RING(B, st = "Int", s1 = "2") = "export Ring\nstruct Ring{T$B}; items::Vector{T}; end\nBase.iterate(b::Ring{T}) where {T$B} = isempty(b.items) ? nothing : (b.items[1], $s1)\nBase.iterate(b::Ring{T}, i::$st) where {T$B} = nothing\nBase.length(b::Ring{T}) where {T$B} = length(b.items)\nBase.eltype(::Type{Ring{T}}) where {T$B} = T\n@implement Reiterable{T} Ring{T} where {T$B}\n@implement HasTLength{Int} Ring{T} where {T$B}"
for (n, B, e) in (("open", "", "1"), ("trait", " <: FloatLike", "1.0"), ("union", " <: Union{Int, Float64}", "1"), ("part", " <: Union{Nothing, Int}", "1"), ("mixed", " <: Union{Nothing, FloatLike}", "1.0"))
    g(r, x) = "export h\nfunction h(b::Ring{T})::$r where {T$B}\n$x\nend"; run = "h(Ring([$e, $e]))"
    c("m:any/$n", :pass, g("Bool", "return any(x -> x === x, b)"), run; dep = RING(B))
    c("m:loop/$n", :pass, g("Int", "n = 0\nfor x in b\nn += 1\nend\nreturn n"), run; dep = RING(B))
    c("m:collect/$n", :pass, g("Vector{T}", "r = T[]\nfor x in b\npush!(r, x)\nend\nreturn r"), run; dep = RING(B))
    c("m:first/$n", :pass, g("Union{Nothing, T}", "r = iterate(b)\nreturn r === nothing ? nothing : r[1]"), run; dep = RING(B))
    c("m:state/$n", :refuse, g("Int", "r = iterate(b)\nreturn r === nothing ? 1 : (r[2] * \"a\"; 2)"), run; dep = RING(B))
    c("m:elem/$n", :refuse, g("Int", "r = iterate(b)\nreturn r === nothing ? 1 : (r[1] * \"a\"; 2)"), run; dep = RING(B))
    c("m:elemloop/$n", :refuse, g("Int", "for x in b\nx * \"a\"\nend\nreturn 1"), run; dep = RING(B))
    c("m:two-states/$n", :refuse, g("Int", "n = 0\nfor x in b\nn += 1\nend\nreturn n"), run; dep = RING(B, "Int", "\"s\""))
end
