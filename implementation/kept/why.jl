# why.jl: of what the target program's first check infers itself, how much says so itself, by reason, and how much only rests on such code; and
# how often an instance was inferred again
const FIRST = true
include(joinpath(@__DIR__, "session.jl"))
ms(x) = 1000 * Float64(reinterpret(Float16, x))
b = TW._build_base()
keep = CC.ClosedCheck(b; kept = true); CC.closed_errors!(keep.tables); keep.noted = Any[]
TW._CHECKS_KEPT[b] = keep
println("target: ", ask(M1)[2], " ms")
own = keep.codes; mi(c) = CC.get_ci_mi(c)
why = IdDict{Any,Set{Symbol}}(); for (m, w) in keep.noted; push!(get!(() -> Set{Symbol}(), why, m), w); end
tally = Dict{Any,Vector{Float64}}()
for c in own
    t = get!(() -> [0.0, 0.0], tally, haskey(why, mi(c)) ? sort!(collect(why[mi(c)])) : [:rests_on_such]); t[1] += 1; t[2] += ms(c.time_infer_self)
end
for (k, v) in sort!(collect(tally); by = x -> -x[2][2]); println(rpad(join(k, ","), 50), Int(v[1]), " instances, ", round(v[2]), " ms"); end
times = Dict{Int,Int}(); for m in unique(mi.(own)); n = count(c -> mi(c) === m, own); times[n] = get(times, n, 0) + 1; end; println("inferred n times: ", sort!(collect(times)))
mods(m) = string(Base.moduleroot(m.def.module)); byroot = Dict{String,Vector{Float64}}()
for c in own; t = get!(() -> [0.0, 0.0], byroot, mods(mi(c))); t[1] += 1; t[2] += ms(c.time_infer_self); end; println(byroot)
for w in (:members, :final_choice, :final_lookup, :final_match, :final_meet, :final_disjoint, :final_apply, :final_constant, :local, :member, :member_open)
    println("== ", w)
    for m in first(unique(first.(filter(p -> p[2] === w, keep.noted))), parse(Int, get(ENV, "TOP", "60"))); println("   ", first(string(m), 200)); end
end
println("== rests on such, Julia's")
for c in filter(c -> !haskey(why, mi(c)) && mods(mi(c)) == "Base" && c.max_world == typemax(UInt), own); println("   ", first(string(mi(c)), 170)); end
