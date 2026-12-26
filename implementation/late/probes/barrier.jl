# a function barrier: data whose type the caller does not know goes by one dynamic call into a function that then runs specialised.   julia barrier.jl <program> <calls> <elements>
struct Pt; x::Float64; y::Float64; end
struct Box; data; f; end                                                   # fields without a type
k_loop(v) = (s = zero(eltype(v)); for x in v; s += x * 2; end; s)
k_mapsum(v) = sum(x -> x^2 + 1, v)
k_closure(f, v) = (s = 0.0; for x in v; s += f(x); end; s)
k_struct(v) = (s = 0.0; for p in v; s += p.x * p.y; end; s)
k_dict(d) = (s = 0; for (k, x) in d; s += k + x; end; s)
k_strings(v) = (n = 0; for s in v; n += length(s); end; n)
k_sort(v) = sort(v)[1]
k_broadcast(v) = (w = v .* 2 .+ 1; w[end])
k_type(T, n) = (s = zero(T); for i in 1:n; s += T(i); end; s)
k_matrix(A) = (s = 0.0; for j in axes(A, 2), i in axes(A, 1); s += A[i, j]; end; s)
k_comprehension(v) = length([x + 1 for x in v if x > 0])
k_enumerate(v) = (s = 0.0; for (i, x) in enumerate(v); s += i * x; end; s)
k_fill!(w, v) = (for i in eachindex(w, v); w[i] = v[i] + 1; end; w[1])
struct Wrap{T} <: AbstractVector{T}; v::Vector{T}; end
Base.size(w::Wrap) = size(w.v); Base.getindex(w::Wrap, i::Int) = 2 * w.v[i]
k_passed(f, v) = sum(f, v)
k_keyword(v; k = 2.0) = (s = 0.0; for x in v; s += k * x; end; s)
k_missing(v) = (s = 0.0; for x in v; x === missing || (s += x); end; s)
k_columns(t) = (s = 0.0; for i in eachindex(t.a, t.b); s += t.a[i] * t.b[i]; end; s)
n = parse(Int, ARGS[3]); fl = [Float64(mod(i * 7919, 1009)) for i in 1:n]
const data = Dict{String,Any}("loop" => (k_loop, fl), "mapsum" => (k_mapsum, fl), "closure" => (k_closure, x -> x + 1, fl), "struct" => (k_struct, [Pt(x, 1.0) for x in fl]), "dict" => (k_dict, Dict(i => i for i in 1:n)),
    "strings" => (k_strings, [string(i) for i in 1:n]), "sort" => (k_sort, fl), "broadcast" => (k_broadcast, fl), "type" => (k_type, Float64, n), "matrix" => (k_matrix, reshape(repeat(fl, 4), n, 4)),
    "comprehension" => (k_comprehension, fl), "enumerate" => (k_enumerate, fl), "fill" => (k_fill!, zeros(n), fl),
    "wrapper" => (k_loop, Wrap(fl)), "wrapsum" => (sum, Wrap(fl)), "basemap" => (map, x -> x + 1, fl), "passedon" => (k_passed, x -> x^2, fl), "keyword" => (k_keyword, fl), "missing" => (k_missing, Union{Missing,Float64}[x > 500 ? missing : x for x in fl]),
    "columns" => (k_columns, (a = fl, b = 2 .* fl, c = collect(1:n))))
# the caller: its box's fields have no type, so that the call is dynamic
main1(b::Box, m) = (for _ in 1:m; b.f(b.data); end)
main2(b::Box, m) = (for _ in 1:m; b.f(b.data[1], b.data[2]); end)
t = data[ARGS[1]]; m = parse(Int, ARGS[2]); GC.gc()
length(t) == 2 ? main1(Box(t[2], t[1]), m) : main2(Box((t[2], t[3]), t[1]), m)
