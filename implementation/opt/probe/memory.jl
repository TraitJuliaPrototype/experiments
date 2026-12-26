# 10^7 cells, a tenth of them missing, in five forms: bytes, reading CSV cells into a column, the sum of those there, dropmissing, a sort key.   julia memory.jl
include("Options.jl"); using .Options, Random
module F   # the other layout of the same type: a flag and a value
struct OptF{T}; has::Bool; value::T; OptF{T}(x) where {T} = new{T}(true, x); OptF{T}(::Missing) where {T} = new{T}(false); end
Base.ismissing(x::OptF) = !x.has
@inline Base.getindex(x::OptF) = x.has ? x.value : error("missing")
end
struct Split{T} <: AbstractVector{Option{T}}; value::Vector{T}; has::Vector{Bool}; end          # values and flags apart
Base.size(v::Split) = size(v.value); Base.IndexStyle(::Type{<:Split}) = IndexLinear()
Base.@propagate_inbounds Base.getindex(v::Split{T}, i::Int) where {T} = v.has[i] ? Option{T}(v.value[i]) : Option{T}(missing)
Base.push!(v::Split{T}, x::T) where {T} = (push!(v.value, x); push!(v.has, true); v)
Base.push!(v::Split{T}, ::Missing) where {T} = (push!(v.value, zero(T)); push!(v.has, false); v)
put!(v::Vector{Option{T}}, x) where {T} = push!(v, Option{T}(x)); put!(v::Vector{F.OptF{T}}, x) where {T} = push!(v, F.OptF{T}(x)); put!(v::Vector, x) = push!(v, x); put!(v::Split, x) = push!(v, x)
function fill!!(v, s, spans); for r in spans; isempty(r) ? put!(v, missing) : put!(v, tryparse(Float64, SubString(s, first(r), last(r)))::Float64); end; return v; end
total(v) = (s = 0.0; for x in v; ismissing(x) || (s += x[]); end; s)
total(v::Vector{Union{Missing,Float64}}) = (s = 0.0; for x in v; x === missing || (s += x); end; s)
simd(v) = (s = 0.0; @inbounds @simd for i in eachindex(v); x = v[i]; s += ismissing(x) ? 0.0 : x[]; end; s)
simd(v::Vector{Union{Missing,Float64}}) = (s = 0.0; @inbounds @simd for i in eachindex(v); x = v[i]; s += x === missing ? 0.0 : x; end; s)
there(v) = (o = Float64[]; for x in v; ismissing(x) || push!(o, x[]); end; o)
there(v::Vector{Union{Missing,Float64}}) = (o = Float64[]; for x in v; x === missing || push!(o, x); end; o)
# as the table's dropmissing: a mask, the row numbers, the cells
function drop(v); keep = fill(true, length(v)); for i in eachindex(keep); ismissing(v[i]) && (keep[i] = false); end; idx = findall(keep); o = Vector{Float64}(undef, length(idx)); for k in eachindex(idx); o[k] = v[idx[k]][]; end; o; end
function drop(v::Vector{Union{Missing,Float64}}); keep = fill(true, length(v)); for i in eachindex(keep); v[i] === missing && (keep[i] = false); end; idx = findall(keep); w = Vector{Union{Missing,Float64}}(undef, length(idx)); for k in eachindex(idx); w[k] = v[idx[k]]; end; convert(Vector{Float64}, w); end
const SINK = Ref{Any}(0)          # each result is stored, so that no loop is dropped
best(f, n = 5) = (f(); minimum(@elapsed(SINK[] = f()) for _ in 1:n) * 1e3)
const N = 10^7
rng = Xoshiro(1); raw = [rand(rng) < 0.1 ? missing : round(100rand(rng); digits = 3) for _ in 1:N]
io = IOBuffer(); spans = UnitRange{Int}[]; for x in raw; a = position(io) + 1; x === missing || print(io, x); push!(spans, a:position(io)); write(io, ','); end; s = String(take!(io))
C = Vector{Union{Missing,Float64}}(raw)
A = Option{Float64}[x for x in raw]; B = F.OptF{Float64}[F.OptF{Float64}(x) for x in raw]; S = Split{Float64}([x === missing ? 0.0 : x for x in raw], [x !== missing for x in raw]); P = Float64[x === missing ? NaN : x for x in raw]
println(rpad("ms, least of 5 (read: of 2)", 30), lpad("bytes/cell", 11), lpad("read", 9), lpad("sum", 9), lpad("sum simd", 9), lpad("there", 9), lpad("drop", 9), lpad("sum(skipm.)", 12), lpad("sortperm", 10))
for (name, v, mk) in (("Union{Missing,Float64}", C, () -> Union{Missing,Float64}[]), ("Option: one union field", A, () -> Option{Float64}[]), ("Option: flag, value", B, () -> F.OptF{Float64}[]), ("Option: values, flags apart", S, () -> Split{Float64}(Float64[], Bool[])))
    @assert total(v) ≈ total(C) && drop(v) == drop(C) == there(v)
    skip = v isa Union{Vector{<:F.OptF}} ? NaN : best(() -> sum(skipmissing(v)))
    srt = v isa Union{Vector{<:F.OptF},Split} ? NaN : best(() -> sortperm(v), 1)
    println(rpad(name, 30), lpad(round(Base.summarysize(v) / N; digits = 2), 11), join(lpad(round(x; digits = 1), k) for (x, k) in ((best(() -> fill!!(mk(), s, spans), 2), 9), (best(() -> total(v)), 9), (best(() -> simd(v)), 9), (best(() -> there(v)), 9), (best(() -> drop(v)), 9), (skip, 12), (srt, 10)))); flush(stdout)
end
println("a Vector{Float64} without gaps: sum ", round(best(() -> sum(P)); digits = 1), " ms")
println("inline in an array, bytes: ", join((string(T, " ", Base.allocatedinline(T), " ", sizeof(T)) for T in (Option{Float64}, Option{String}, F.OptF{Float64}, F.OptF{String}, Option{Bool})), "; "))
strs = [rand(rng) < 0.1 ? missing : string(rand(rng, 1:1000)) for _ in 1:10^6]
lens(v) = (n = 0; for x in v; ismissing(x) || (n += ncodeunits(x[])); end; n)
lens(v::Vector{Union{Missing,String}}) = (n = 0; for x in v; x === missing || (n += ncodeunits(x)); end; n)
for (name, V) in (("Union{Missing,String}", Union{Missing,String}), ("Option{String}, one union field", Option{String}), ("Option{String}, flag, value", F.OptF{String}))
    mk() = (o = V[]; for x in strs; push!(o, V === Union{Missing,String} ? x : V(x)); end; o); v = mk()
    println(rpad(name, 34), "10^6 cells: fill ", round(best(mk); digits = 1), " ms, ", @allocated(mk()) ÷ 10^6, " bytes a cell; read all ", round(best(() -> lens(v)); digits = 1), " ms")
end
println("conversions, ms: Option to union ", round(best(() -> convert(Vector{Union{Missing,Float64}}, A)); digits = 1), ", union to Option ", round(best(() -> convert(Vector{Option{Float64}}, C)); digits = 1), ", coalesce.(v, 0) ", round(best(() -> coalesce.(A, 0)); digits = 1), " (union: ", round(best(() -> coalesce.(C, 0.0)); digits = 1), "), coalesce.(v, 0) .> 1 ", round(best(() -> coalesce.(A, 0) .> 1); digits = 1), " (union: coalesce.(v .> 1, false) ", round(best(() -> coalesce.(C .> 1, false)); digits = 1), "), map.(log, v) ", round(best(() -> map.(log, A)); digits = 1), " (union: log.(v) ", round(best(() -> log.(C)); digits = 1), ")")
