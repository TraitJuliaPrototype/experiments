# Definitions rule 10 judges (question (d)). Base's `show` is declared to return `Nothing`, `isless` a `Bool`. DEFS names one way.
using TraitWorld
const W = get(ENV, "DEFS", "none")
struct Lamp; x::Int; end
if W == "main"
    Base.show(io::IO, l::Lamp) = l.x
elseif W == "submodule"
    @eval module App; module In; import ...Lamp; Base.show(io::IO, l::Lamp) = l.x; end; end
elseif W == "intobase"
    @eval Base show(io::IO, l::Main.Lamp) = l.x
elseif W == "enforce"
    @eval module En; using TraitWorld; import ..Lamp; @enforce_fully_typed Base.show(io::IO, l::Lamp) = l.x; end
elseif W == "sourcepkg"
    push!(LOAD_PATH, joinpath(@__DIR__, "pk")); using SrcPkg
elseif W == "reach"        # an earlier method's result changes with a later definition
    helper(l::Lamp) = nothing
    Base.show(io::IO, l::Lamp) = helper(l)
    @eval helper(l::Lamp) = l.x
elseif W == "reachpkg"     # the same, the later definition evaluated into another module than the first
    @eval module Pa; import ..Lamp; helper(l) = nothing; Base.show(io::IO, l::Lamp) = helper(l); end
    @eval Pa.helper(l::Lamp) = l.x
end
function (@main)(args::Vector{String})::Cint
    println(Core.stdout, "answer 1")
    return 0
end
