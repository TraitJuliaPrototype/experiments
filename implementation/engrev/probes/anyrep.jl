include("lib.jl")
C = "const WX = Any[1, 2.0]\n"
rep(M) = println(clean(first(Base.invokelatest(sprint, show, MIME"text/plain"(), Base.invokelatest(check_bounds, Base.invokelatest(getglobal, Main, M))), 1500)))
show_(M) = for v in Base.invokelatest(check_bounds, Base.invokelatest(getglobal, Main, M)).verdicts; println(v.method.name, " residuals: ", clean(string([(r.kind, r.what) for r in v.residuals]))); for c in v.record; println("   record ", clean(first(string(c), 300))); end; end
mod("P2", C*"export g\nfunction g(v::Vector{Int}, x::Int)::Vector{Int}\n    return push!(v, WX[1])\nend"); rep(:P2); show_(:P2)
mod("P3", C*"export g\nfunction g(v::Vector{Int}, x::Int)::Bool\n    return isequal(x, WX[1])\nend"); rep(:P3); show_(:P3)
mod("P9", C*"export g\nfunction g(x::Int)::Int\n    return hash(WX[1]) > 3 ? 1 : 2\nend"); rep(:P9); show_(:P9)
mod("P10", C*"export g\nfunction g(x::Int)::String\n    return sprint(show, WX[1])\nend"); rep(:P10); show_(:P10)
mod("P11", C*"export g\nfunction g(x::Int)::Int\n    return length(collect(WX))\nend"); rep(:P11); show_(:P11)
mod("P12", C*"export g\nfunction g(x::Int)::Int\n    return count(iszero, WX)\nend"); rep(:P12); show_(:P12)
mod("P13", C*"export g\nfunction g(x::Int)::Vector{Int}\n    return Vector{Int}(WX)\nend"); rep(:P13); show_(:P13)
mod("P14", C*"export g\nfunction g(x::Int)::Nothing\n    println(WX[1])\n    return nothing\nend"); rep(:P14); show_(:P14)
