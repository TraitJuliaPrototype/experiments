# J9 (findings 380, 355: another owner's call typed at the constants its caller knows): an entry of any number of arguments that indexes past the sampled length, after a check of it
(id = "J9", way = "an entry of any number of arguments that indexes past the sampled length, after a check of it", finding = "ne9, 380", expect = :pass,
 package = raw"""
module N9_J9
using TraitWorld
@enforce_fully_typed @trait_module
export j9
j9(a::Int...)::Int = length(a) > 1 ? a[2] : 1
end
""",
 program = raw"""
module N9_ProgJ9; using ..N9_J9; main(args::Vector{String}) = j9(length(args), 2); end
""",
 check = (:holds, "N9_J9.j9(1, 2) == 2 && N9_J9.j9(1) == 1"))
