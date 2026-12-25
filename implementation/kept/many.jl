# many.jl ports|comp <entries> <seed>: `fully_typed` at many entries (rec's: the instances that the ports' images hold, or comp's 30 calls), one after another in a random
# order: one side of the comparison (sides.jl, `many.sh`), with what the checks before each left, in this session and in others, or from nothing.
using TraitWorld, Random; ARGS_ = copy(ARGS); const TW_ = TraitWorld
src = read(joinpath(@__DIR__, "..", "rec", "orders.jl"), String); empty!(ARGS); append!(ARGS, [ARGS_[1], "check", "1", "2000"])
include_string(Main, replace(src, r"\nmain\(\)\s*$" => "\n"), joinpath(@__DIR__, "..", "rec", "orders.jl"))
es = sort!(entries(); by = m -> string(m.specTypes)); shuffle!(Xoshiro(1), es); es = es[1:min(end, parse(Int, ARGS_[2]))]
include(joinpath(@__DIR__, "sides.jl"))
again() = TW_._EMPTY_ENTRY[]
ask(mi) = (t = @elapsed r = TW_.fully_typed_by_type(mi.specTypes); (r, t))
n = 0; tk = 0.0; ok = 0
for e in shuffle(Xoshiro(parse(Int, ARGS_[3])), es)
    before_question(); a = again(); r, t = ask(e); global n += again() !== a; global tk += t; global ok += isfullytyped(r); answer(string(e.specTypes), r, 1000t)
end
println(NEVER ? "from nothing: " : "kept, image loaded $(TW_._LIST_LOADED[] !== nothing): ", length(es), " entries, ", round(tk; digits = 2), " s, accepted ", ok, NEVER ? "" : ", asked again from nothing $n")
