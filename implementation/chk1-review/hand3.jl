# E: code kept in what an entry returns, by Julia's code or by its own; the same at concrete types; F: missing methods at the module's own
# concrete types, which no member decides.
G = "export g\n"
for (n, body, call) in (("map", "Iterators.map(y -> nosuch(y), v)", "collect(g([1]))"), ("filter", "Iterators.filter(y -> nosuch(y), v)", "collect(g([1]))"),
        ("generator", "Base.Generator(y -> nosuch(y), v)", "collect(g([1]))"), ("genexpr", "(nosuch(y) for y in v)", "collect(g([1]))"), ("closure", "() -> nosuch(v)", "g([1])()"),
        ("some", "Some(() -> nosuch(v))", "something(g([1]))()"), ("pair", "1 => (() -> nosuch(v))", "g([1]).second()"), ("tuple", "(1, () -> nosuch(v))", "g([1])[2]()"),
        ("comp", "(y -> nosuch(y)) ∘ length", "g([1])(1)"), ("fix", "Base.Fix1((a, b) -> nosuch(a), 1)", "g([1])(1)"), ("takewhile", "Iterators.takewhile(y -> nosuch(y), v)", "collect(g([1]))"),
        ("ref", "Ref(() -> nosuch(v))", "g([1])[]()"), ("vec", "[() -> nosuch(v)]", "g([1])[1]()"), ("lazycat", "Iterators.flatten((Iterators.map(y -> nosuch(y), v), v))", "collect(g([1]))"))
    c("E:$n-open", :refuse, G * "function g(v::Vector{T}) where {T}\nreturn $body\nend", call)
    c("E:$n-conc", :refuse, G * "function g(v::Vector{Int})\nreturn $body\nend", call)
end
for (n, body, call) in (("map", "collect(Iterators.map(y -> nosuch(y), v))", "g([1])"), ("sum", "sum(Iterators.map(y -> nosuch(y), v))", "g([1])"), ("vec", "[() -> nosuch(v)][1]()", "g([1])"))
    c("E:used-$n-open", :refuse, G * "function g(v::Vector{T}) where {T}\nreturn $body\nend", call)
end
NO = "struct No; x::Int; end\nexport No\n"
for (n, body, call) in (("max", "maximum(x -> No(1), v)", "g([1, 2])"), ("sum", "sum(x -> No(1), v)", "g([1, 2])"), ("sortby", "sort(v; by = x -> No(1))", "g([2, 1])"), ("sort", "sort([No(1), No(2)])", "g([1])"),
        ("max0", "maximum([No(1), No(2)])", "g([1])"), ("sum0", "sum([No(1), No(2)])", "g([1])"), ("float", "Float64[No(1)]", "g([1])"), ("parse", "push!(Int[], No(1))", "g([1])"), ("iter", "collect(No(1))", "g([1])"), ("plus", "No(1) + No(2)", "g([1])"))
    c("F:$n-open", :refuse, G * NO * "function g(v::Vector{T}) where {T}\n$body\nreturn 1\nend", call)
    c("F:$n-conc", :refuse, G * NO * "function g(v::Vector{Int})\n$body\nreturn 1\nend", call)
end
