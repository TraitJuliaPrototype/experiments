# Gate (findings 465, 467; compiler §4.8): the two bits a type keeps about its bounds, whether an application in it can ask an
# open set. `../m424/bits.jl` computes them from the declarations for every type that is reachable (the library's image,
# types named in their own supertype before that is known, after a membership) and compares: none is missing. Then those
# types are applied with no member, a member, the membership ended, and a member again.
#     julia --project=<TraitWorld> n182_bounds_bits.jl
# project: TraitWorld
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project())
out = IOBuffer(); p = run(pipeline(ignorestatus(`$J --startup-file=no --project=$P $(joinpath(@__DIR__, "..", "m424", "bits.jl"))`); stdout = out, stderr = out))
s = String(take!(out)); print(s); n = count(l -> endswith(l, "right"), split(s, '\n'))
success(p) && n == 7 && !occursin("WRONG", s) || (println("n182_bounds_bits: FAILED"); exit(1))
println("n182_bounds_bits: OK")
