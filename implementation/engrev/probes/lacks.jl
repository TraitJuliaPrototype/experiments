include("lib.jl")
rep(M) = for v in Base.invokelatest(check_bounds, Base.invokelatest(getglobal, Main, M)).verdicts; println(v.method.name, " residuals: ", clean(first(string([(r.kind, r.what) for r in v.residuals]), 1500))); end
mod("S2", "export g\nfunction g(v::Vector{T}, x::T)::Vector{T} where {T}\n    return sort(v)\nend"); rep(:S2)
println(clean(Base.invokelatest(sprint, show, MIME"text/plain"(), Base.invokelatest(check_bounds, Main.S2))))
println(clean(Base.invokelatest(sprint, show, MIME"text/plain"(), Base.invokelatest(builds_ahead, Main.S2))))
mod("S3", "export g\nfunction g(v::Vector{T}, x::T)::Bool where {T}\n    return isless((x, 1), (x, 2))\nend"); rep(:S3)
