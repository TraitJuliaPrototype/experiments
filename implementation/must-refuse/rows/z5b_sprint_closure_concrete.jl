# Z5b (the review of FT-S3, hole 1, at concrete types): Z5 with a capturing closure in place of a named function. The
# closure's type is concrete and no constant, so the stop settles `sprint` at `String` and does not infer it: the
# closure's body, the module's own code, is never read, and its "no method" (`show_s5b(::IOBuffer, ::Int)`) is lost.
(id = "Z5b", way = "a declared higher-order function calls back a capturing closure (sprint), concrete types", finding = "FT-S3 review, hole 1", expect = :refuse,
 package = raw"""
module MR_PZ5b
using TraitWorld
@enforce_fully_typed @trait_module
export describe5b
show_s5b(io::IO, s::String) = print(io, s)
describe5b(x::Int)::String = sprint(io -> show_s5b(io, x))
end
""",
 check = (:holds, "false"))
