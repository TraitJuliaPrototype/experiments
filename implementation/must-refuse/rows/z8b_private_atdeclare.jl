# Z8b (the review of FT-S3, hole 3): Z8 with the non-public function declared by `@declare`, so that its TypeName holds
# an entry. The stop trusts every declared signature of a module whose check passed; the check read only its entries.
(id = "Z8b", way = "a checked package's non-public @declare'd function, reached from no entry", finding = "FT-S3 review, hole 3", expect = :refuse,
 package = raw"""
module MR_PZ8bA
using TraitWorld
@enforce_fully_typed @trait_module
export ok8b
ok8b(x::Int)::Int = x + 1
g8b(s::String) = 1
@declare hidden8b(x::Int)::Int
hidden8b(x::Int) = g8b(x)
end
module MR_PZ8bB
using TraitWorld, ..MR_PZ8bA
@enforce_fully_typed @trait_module
export h8b
h8b(x::Int)::Int = MR_PZ8bA.hidden8b(x) + 1
end
""",
 check = (:holds, "false"))
