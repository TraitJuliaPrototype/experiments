# C-192 q7 (E-615): the scan's two sites in the ODE program's check (Base's `promote_type(::Type{Bool}, ::Type{<:Integer})`
# and its mirror: a φ typed `Type{<:Integer}` joining a value typed `Any`), in this tree's session code and on vanilla
# Julia: is the φ Julia's own?
#     julia q7_promote_type.jl         (no project)
include(joinpath(@__DIR__, "scan", "phiscan.jl"))
println("# q7: julia ", Base.GIT_VERSION_INFO.commit_short, " ", VERSION)
for T in ((Type{Bool}, Type{<:Integer}), (Type{<:Integer}, Type{Bool}))
    for (src, rt) in Base.code_typed(promote_type, T)
        println("promote_type", T, " (", rt, "): ", PhiScan.scan_code(src; tested = true))
        for (i, st) in enumerate(src.code)
            println("    ", i, ": ", first(string(st), 140), " :: ", src.ssavaluetypes[i])
        end
    end
end
println("q7: done")
