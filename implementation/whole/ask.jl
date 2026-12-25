# whether naming a cell's type builds at the types a table has, as a second package's check asks it
using TraitWorld, TraitTables
const TC = TraitTables.TableCore
for V in (Vector{Float64}, Vector{Union{Missing,Float64}}, Vector{String}), package in (false, true)
    r = TraitWorld.fully_typed_by_type(Tuple{typeof(TC.summarize), V, String}; package)
    println("ASK\tsummarize\t$V\tpackage=$package\t", isfullytyped(r), "\tsites $(length(r.sites)) session $(length(r.session_sites))")
    isfullytyped(r) && isempty(r.session_sites) || (show(stdout, MIME"text/plain"(), r); println())
end
tt(x::Float64) = string(typeof(x))
nn(x::Float64) = String(nameof(typeof(x)))
for f in (tt, nn), package in (false, true)
    r = TraitWorld.fully_typed_by_type(Tuple{typeof(f), Float64}; package); println("ASK\t$f\tpackage=$package\t", isfullytyped(r), "\t", length(r.session_sites))
end
