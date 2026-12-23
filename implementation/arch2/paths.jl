# the originals, read only
const ROOT = normpath(joinpath(@__DIR__, "../../../.."))
const DS = joinpath(ROOT, ".julia-depot/packages/DataStructures/IwRP2")
const OC = joinpath(ROOT, ".julia-depot/packages/OrderedCollections", first(readdir(joinpath(ROOT, ".julia-depot/packages/OrderedCollections"))), "src/OrderedCollections.jl")
const STD = joinpath(ROOT, "wt/s475r-julia2/usr/share/julia/stdlib/v1.13")
const TOMLSRC = joinpath(ROOT, "wt/s475r-julia2/base/toml/printer.jl")
