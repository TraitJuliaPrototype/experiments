# In a session of serve.sh: the port's two modules read again from the stage's tree, as modules of the session (`PORT.ODECore`); the others are the packages'.
const LIBS = "/p/projects/coen/julia-trait-bound/wt/ode-root/TraitDifferentialEquations/lib"
function port()
    function text(p)
        s = read(p, String)
        for m in collect(eachmatch(r"^include\(\"(.*)\"\)$"m, s)); s = replace(s, m.match => text(joinpath(dirname(p), m.captures[1]))); end
        s = replace(s, r"^using TraitArrayTools( |$)"m => s"using ..TraitArrayTools\1", "import TraitArrayTools:" => "import ..TraitArrayTools:",
                    "using TraitIndexing " => "using ..TraitIndexing ", "import TraitIndexing:" => "import ..TraitIndexing:", "import ForwardDiff" => "import ..ForwardDiff")
        return replace(s, r"^if Base.generating_output\(true\)"m => "if false")
    end
    M = Core.eval(Main, :(module $(Symbol(:PORT, time_ns())) end))
    Core.eval(M, :(const TraitIndexing = $(TraitDifferentialEquations.TraitIndexing); const ForwardDiff = $(TraitDifferentialEquations.ForwardDiff)))
    for l in ("TraitArrayTools", "ODECore"); f = joinpath(LIBS, l, "src", l * ".jl"); Base.invokelatest(Base.include_string, M, text(f), l * ".jl"); end
    return M
end
"Every entry's verdict, by method; those that fail with their faults."
function whole(M; o...)
    r = Base.invokelatest(B.check_bounds, M)
    c = Dict{Symbol,Int}(); for v in r.verdicts; c[v.verdict] = get(c, v.verdict, 0) + 1; end
    println(nameof(M), ": ", length(r.verdicts), " entries ", c)
    show_verdicts((; verdicts = [v for v in r.verdicts if v.verdict !== :pass]); o...)
    return r
end
