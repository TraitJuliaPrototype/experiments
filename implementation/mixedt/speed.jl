# Does the small-union fast path survive when the union is held inside one type? (E-1019)
# julia speed.jl missing|numbers     one core, about a minute; plain Julia, no package
struct OneOf{U}; held::U; end                       # one type that values have, a small union inside
struct AsOne{U,V<:AbstractVector{U}} <: AbstractVector{OneOf{U}}; v::V; end   # the same array seen so, no copy
Base.size(a::AsOne) = size(a.v)
Base.IndexStyle(::Type{<:AsOne}) = IndexLinear()
Base.@propagate_inbounds Base.getindex(a::AsOne{U}, i::Int) where {U} = OneOf{U}(a.v[i])
Base.@propagate_inbounds Base.setindex!(a::AsOne{U}, x::OneOf{U}, i::Int) where {U} = (a.v[i] = x.held; a)
AsOne(v::AbstractVector{U}) where {U} = AsOne{U,typeof(v)}(v)

val(x) = x; val(x::OneOf) = x.held
Base.isless(a::OneOf{U}, b::OneOf{U}) where {U} = isless(a.held, b.held)
Base.:+(a::OneOf{U}, b::OneOf{U}) where {U} = OneOf{U}(a.held + b.held)

# 1. generic code that only moves elements; 2. a test per element; 3. an operation of two elements; 4. a sort
function keepat(v::AbstractVector{T}, m) where {T}; w = T[]; sizehint!(w, length(v)); @inbounds for i in eachindex(v); m[i] && push!(w, v[i]); end; w; end
function present(v::AbstractVector); s = 0.0; @inbounds for i in eachindex(v); x = val(v[i]); x === missing || (s += x); end; s; end
function largest(v::AbstractVector{T}) where {T}; m = v[1]; @inbounds for i in 2:length(v); isless(m, v[i]) && (m = v[i]); end; m; end
function total(v::AbstractVector{T}) where {T}; s::T = v[1]; @inbounds for i in 2:length(v); s = s + v[i]; end; s; end
function rev!(w, v); n = length(v); @inbounds for i in 1:n; w[i] = v[n+1-i]; end; w; end

const SINK = Ref{Any}()                             # every result is kept, or the compiler drops the work
@noinline timed(f) = (t = time_ns(); r = f(); t = time_ns() - t; SINK[] = r; t / 1e6)
best(f, n = 5) = (timed(f); minimum(timed(f) for _ in 1:n))
row(n, xs...) = println(rpad(n, 44), join([x isa Float64 ? lpad(round(x; digits = 2), 9) : lpad(x, 9) for x in xs]))

const N = 10^6
make(::Type{Union{Missing,Float64}}) = Union{Missing,Float64}[i % 10 == 0 ? missing : (i * 7919 % 10007) / 3 for i in 1:N]
make(::Type{Union{Int,Float64}}) = Union{Int,Float64}[i % 3 == 0 ? i % 1009 : (i * 7919 % 10007) / 3 for i in 1:N]
function run(::Type{U}) where {U}
    v = make(U); w = OneOf{U}[OneOf{U}(x) for x in v]; a = AsOne(v); m = [i % 2 == 0 for i in 1:N]
    println("\n== ", U, ", ", N, " elements, ms, least of 5; bytes an element: ", Base.summarysize(v) / N, " and ", Base.summarysize(w) / N)
    row("", "union", "held", "view", "Any")
    y = Any[v...]
    row("keep half, into a new Vector{T}", (best(() -> keepat(x, m)) for x in (v, w, a, y))...)
    row("reverse, into an array there is", best(() -> rev!(similar(v), v)), best(() -> rev!(similar(w), w)), best(() -> rev!(AsOne(similar(v)), a)), best(() -> rev!(similar(y), y)))
    row("a test and a sum", (best(() -> present(x)) for x in (v, w, a, y))...)
    row("the largest, by isless", (best(() -> largest(x)) for x in (v, w, a, y))...)
    U === Union{Int,Float64} && row("the total, +", (best(() -> total(x)) for x in (v, w, a, y))...)
    row("sort", best(() -> sort(v), 2), best(() -> sort(w), 2), best(() -> sort!(AsOne(copy(v))), 2), best(() -> sort(y), 2))
    println("   same values: ", isequal(val.(sort(w)), sort(v)), " ", isequal(val.(keepat(a, m)), keepat(v, m)), " ", isequal(val(largest(a)), largest(v)))
end
println("julia ", VERSION, ", ", Sys.CPU_NAME, ", load ", round.(Sys.loadavg(); digits = 1))
run(ARGS[1] == "missing" ? Union{Missing,Float64} : Union{Int,Float64})
