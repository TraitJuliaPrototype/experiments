# hiddentime.jl: the time of the test for a hidden recursion (`_hidden_recursion`) in a session's questions, and what it reads; PROFILE=1: where it goes
include(joinpath(@__DIR__, "session.jl"))
using Profile
src = read(joinpath(pkgdir(TW), "src", "fullytyped.jl"), String)
i = first(findfirst("function _hidden_recursion(", src)); j = last(findnext("\nend\n", src, i))
Core.eval(TW, Meta.parse(replace(src[i:j], "function _hidden_recursion(" => "function _timed(")))
Profile.init(n = 10^7, delay = 0.0002); const PROFILED = get(ENV, "PROFILE", "") == "1"
Core.eval(TW, quote
    function _hidden_recursion(keep::CC.ClosedCheck, held::IdSet{Any}, world::UInt)
        t = [(@elapsed _timed(keep, held, world)) for _ in 1:4]
        println("the test: ", round.(1000 .* t; digits = 1), " ms; own code ", length(keep.codes), ", frames ", length(keep.uncached), ", of instances ", length(unique(f[1] for f in keep.uncached)), "; kept calls of ", [length(c.callers) for c in _KEPT_CALLS])
        $PROFILED && Main.Profile.@profile (for _ in 1:20; _timed(keep, held, world); end)
        return _timed(keep, held, world)
    end
end)
for (n, m) in ("second" => M2, "target" => M1); println(n); ask(m); end
PROFILED && Profile.print(IOContext(stdout, :displaysize => (100000, 200)); mincount = 200, noisefloor = 0, maxdepth = 40)
