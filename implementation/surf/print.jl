using TraitWorld
fs = Any[(Vector{Float64},), (Vector{Int},), (Vector{String},), (Vector{Union{Missing,Float64}},), (Matrix{Float64},), (@NamedTuple{a::Int,b::Float64},), (Tuple{Int,String},),
      (Pair{String,Int},), (Dict{String,Int},), (Set{Int},), (UnitRange{Int},), (Symbol,), (Float32,), (Complex{Float64},), (Union{Missing,Float64},), (Union{Nothing,Int},), (Vector{Vector{Int}},), (Rational{Int},), (Some{Int},), (Vector{Any},)]
struct Pt; x::Float64; y::Int; end
push!(fs, (Pt,), (Vector{Pt},))
main1(x) = (println(x); nothing)
main2(x) = (string("a ", x); nothing)
main3(x) = (show(stdout, MIME"text/plain"(), x); nothing)
for (n, m) in (("println", main1), ("string", main2), ("show plain", main3)), a in fs
    r = try fully_typed(m, a) catch e; println(n, " ", a[1], ": raised ", first(sprint(showerror, e), 150)); continue end
    println(n, " ", a[1], ": ", isfullytyped(r) ? "ok" : string("NO ", length(r.sites), " calls, ", length(r.nomethods), " no method, ", length(r.causes), " causes"))
    if !isfullytyped(r)
        for c in first(r.causes, 6); println("      ", c.file, ":", c.line, " `", c.what, "` ", c.why, "  x", length(c.calls)); end
    end
    flush(stdout)
end
