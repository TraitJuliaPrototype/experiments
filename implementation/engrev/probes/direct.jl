# the same missing method: directly, through a function of the same module, through another checked package
include("lib.jl")
mod("P0", "export Q\nstruct Q; a::Int; end"); Core.eval(Main, :(using Main.P0))
notes(M) = println("    residuals: ", join([string(v.method.name, ": ", isempty(v.residuals) ? "none" : first(clean(string([(r.kind, r.what) for r in v.residuals])), 400)) for v in Base.invokelatest(check_bounds, Base.invokelatest(getglobal, Main, M)).verdicts], "; "))
mod("D1", "using ..P0\nexport h\nfunction h(a::Int)::Vector{Q}\n    return sort([Q(a), Q(2)])\nend"); notes(:D1)
mod("D2", "using ..P0\nexport h, srt\nfunction srt(v::Vector{T})::Vector{T} where {T}\n    return sort(v)\nend\nfunction h(a::Int)::Vector{Q}\n    return srt([Q(a), Q(2)])\nend"); isdefined(Main, :D2) && notes(:D2)
mod("D3a", "export srt\nfunction srt(v::Vector{T})::Vector{T} where {T}\n    return sort(v)\nend"); mod("D3", "using ..P0, ..D3a\nexport h\nfunction h(a::Int)::Vector{Q}\n    return srt([Q(a), Q(2)])\nend")
mod("D4a", "export srt\nfunction srt(v::Vector{T})::Bool where {T}\n    return v < reverse(v)\nend"); mod("D4", "using ..P0, ..D4a\nexport h\nfunction h(a::Int)::Bool\n    return srt([Q(a), Q(2)])\nend"); run("D4.h(1)"); notes(:D4a); notes(:D4)
mod("D5a", "export tot\nfunction tot(v::Vector{T})::Int where {T}\n    sum(v)\n    return 1\nend"); mod("D5", "using ..P0, ..D5a\nexport h\nfunction h(a::Int)::Int\n    return tot([Q(a), Q(2)])\nend"); isdefined(Main, :D5) && run("D5.h(1)")
