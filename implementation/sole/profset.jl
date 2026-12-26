# where the first check's time in `settle_builds!` goes: inclusive, by function, of the samples under it. julia profset.jl <module>
using TraitWorld, TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations, Profile
const B = TraitWorld.Bounds; const N = Symbol(ARGS[1])
const M = N === :TableCore ? TraitTables.TableCore : N === :CSVCore ? TraitCSV.CSVCore : N === :PlotCore ? TraitMakie.PlotCore : only(m for m in Base.loaded_modules_array() if nameof(m) === N)
Profile.init(n = 10^8, delay = 0.001); t = @timed @profile Base.invokelatest(check_bounds, M)
data, lidict = Profile.retrieve(; include_meta = false)
stacks = Vector{UInt64}[]; let cur = UInt64[]; for ip in data; ip == 0 ? (isempty(cur) || push!(stacks, cur); cur = UInt64[]) : push!(cur, ip); end; end
base(f) = replace(string(f), r"^#+" => "", r"#.*$" => "")
inc = Dict{String,Int}(); n = 0
for s in stacks
    fs = [fr for ip in s for fr in lidict[ip]]
    k = findlast(fr -> occursin("settle_builds!", string(fr.func)), fs); k === nothing && continue
    global n += 1; seen = Set{String}()
    for fr in fs[1:k]; f = string(base(fr.func), " ", basename(string(fr.file))); f in seen || (push!(seen, f); inc[f] = get(inc, f, 0) + 1); end
end
println("== $N: $(round(t.time; digits = 2)) s; samples $(length(stacks)), under settle_builds! $n"); for (k, v) in first(sort(collect(inc); by = x -> -x[2]), 70); println(lpad(v, 6), "  ", k); end
