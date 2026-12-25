# cell.jl: the smallest case of finding 941 and 942 (README, "The first solve"). Two packages are written to a directory of their own and loaded in fresh processes:
# `CellA` has a struct with a bounded parameter, `CellB` a method that passes a `Callable` beside a `Vector{Float64}` to a function with one method. Neither
# declares or tests a membership of `Callable`. Printed: what the lookup of CellB's one call records, and whether the code of CellB's image holds after its own load.
#     julia --project=<TraitWorld> cell.jl <directory> <struct|nostruct>
const TWP = dirname(dirname(Base.locate_package(Base.PkgId(Base.UUID("7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14"), "TraitWorld"))))
dir, which = ARGS; dir = joinpath(dir, which); mkpath(dir)
ids = Dict("CellA" => "11111111-1111-4111-8111-111111111111", "CellB" => "22222222-2222-4222-8222-222222222222")
src = Dict("CellA" => """
module CellA
using TraitWorld
@trait_module
export Num
@trait Num begin end
$(which == "struct" ? "struct Rec{E <: Num}; u::Vector{E}; t::Vector{Float64}; end" : "struct Rec{E}; u::Vector{E}; t::Vector{Float64}; end")
end
""", "CellB" => """
module CellB
using TraitWorld, CellA
@trait_module
g(f, p) = 1
struct Keeps; f::Callable; end
made(k::Keeps, p::Vector{Float64}) = g(k.f, p)
precompile(made, (Keeps, Vector{Float64}))
end
""")
for (n, id) in ids
    mkpath(joinpath(dir, n, "src")); write(joinpath(dir, n, "src", n * ".jl"), src[n])
    write(joinpath(dir, n, "Project.toml"), "name = \"$n\"\nuuid = \"$id\"\nversion = \"0.0.1\"\n[deps]\nTraitWorld = \"7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14\"\n" * (n == "CellB" ? "CellA = \"$(ids["CellA"])\"\n" : ""))
end
import Pkg
Pkg.activate(joinpath(dir, "env"); io = devnull)
Pkg.develop([Pkg.PackageSpec(path = TWP), Pkg.PackageSpec(path = joinpath(dir, "CellA")), Pkg.PackageSpec(path = joinpath(dir, "CellB"))]; io = devnull)
code = raw"""
using CellB
m = only(methods(CellB.made)); r = Ref(UInt(0)); s = Ref(typemax(UInt)); a = Ref(Int32(0))
c = ccall(:jl_matching_methods_cells, Any, (Any, Any, Cint, Cint, UInt, Ptr{UInt}, Ptr{UInt}, Ptr{Int32}), Tuple{typeof(CellB.g), Core.Callable, Vector{Float64}}, nothing, -1, false, Base.get_world_counter(), r, s, a)
println("  the call g(::Callable, ::Vector{Float64}): methods ", length(c isa Core.SimpleVector ? c[1] : c), "; memberships recorded: ", c isa Core.SimpleVector ? join(string.(collect(c[2])), "; ") : "none")
for mi in Base.specializations(m); mi isa Core.MethodInstance && isdefined(mi, :cache) || continue
    println("  code of made in CellB's image, after its own load: ", mi.cache.max_world == typemax(UInt) ? "holds" : "lost"); end
"""
println("CELL ", which == "struct" ? "with `struct Rec{E <: Num}; u::Vector{E}; t::Vector{Float64}; end` in CellA" : "the same, `E` without a bound"); flush(stdout)
cmd = `$(Base.julia_cmd()) --startup-file=no --project=$(joinpath(dir, "env")) -e`
run(`$cmd "using CellB"`); run(`$cmd $code`)
