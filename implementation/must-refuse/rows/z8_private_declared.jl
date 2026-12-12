# Z8 (the review of FT-S3, hole 3): the stop trusts every declared signature of a module whose check passed
# (`declared_entries_trusted` reads the module's mark), but the check read only its entries. A non-public function with
# a written result is reached from no entry, so it was never checked; another package calls it by its qualified name.
(id = "Z8", way = "a checked package's non-public declared function, reached from no entry", finding = "FT-S3 review, hole 3", expect = :refuse,
 package = raw"""
module MR_PZ8A
using TraitWorld
@enforce_fully_typed @trait_module
export ok8
ok8(x::Int)::Int = x + 1
g8(s::String) = 1
_hidden8(x::Int)::Int = g8(x)
end
module MR_PZ8B
using TraitWorld, ..MR_PZ8A
@enforce_fully_typed @trait_module
export h8
h8(x::Int)::Int = MR_PZ8A._hidden8(x) + 1
end
""",
 check = (:holds, "false"))
