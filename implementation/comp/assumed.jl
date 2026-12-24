# assumed.jl : the assumptions of the packages by function, and `check_assumptions` over them once the program and the pairs have run (the types the session knows).
using TraitWorld, Lab
const PK = [Base.require(Main, p) for p in (:Uncertain, :RingBuffers, :SortedMaps, :Numerics, :TextTables, :Lab)]
redirect_stdout(devnull) do; report(TEXT); include(joinpath(@__DIR__, "plain", "pairs.jl")); end
fn(a) = string(a.call isa Type ? Base.unwrap_unionall(a.call).parameters[1] : first(split(a.site.text, '(')))
by = Dict{String,Dict{Symbol,Int}}()
for M in PK, a in assumptions(M; own = true); d = get!(() -> Dict{Symbol,Int}(), by, fn(a)); d[nameof(M)] = get(d, nameof(M), 0) + 1; end
for (f, d) in sort!(collect(by); by = first); println("FUNCTION\t", f, "\t", join(["$k $v" for (k, v) in d], ", ")); end
tot = Dict{Symbol,Int}(); sites = Dict{Any,Set{Symbol}}()
for M in PK
    r = check_assumptions(M; own = true); n = Dict{Symbol,Int}()
    for x in r.rows
        n[x.state] = get(n, x.state, 0) + 1; tot[x.state] = get(tot, x.state, 0) + 1; push!(get!(() -> Set{Symbol}(), sites, (x.assumption.method, x.assumption.site)), x.state)
        x.state === :holds || println("ROW\t", nameof(M), "\t", x.state, "\t", x.assumption.site.text, "\t", first(string(x.sig), 120), "\t", first(replace(x.why, r"\s+" => " "), 220))
    end
    println("CHECK\t", nameof(M), "\t", n)
end
all_(s) = count(v -> v == Set([s]), values(sites))
println("TOTAL\tquestions ", tot, "\tsites ", length(sites), ": hold at every type asked ", all_(:holds), ", some question not told ", count(v -> :unknown in v, values(sites)), ", none told ", all_(:unknown), ", break or no method somewhere ", count(v -> :breaks in v || :no_method in v, values(sites)))
