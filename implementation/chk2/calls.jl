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
