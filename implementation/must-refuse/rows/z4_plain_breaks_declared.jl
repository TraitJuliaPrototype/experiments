# Z4 (FT-S3, traits §6.8, §14.3; rule 22): a plain package's method that breaks Base's declaration (`hash` returning a
# `String`) is reported to its author; a fully typed caller's check settles `hash` at its declaration and asserts the
# result at the call, so the program raises the assertion's `TypeError` where the session would return the string, never
# a value outside `UInt`. The row asks the report (rule 10's verdict in the plain module).
(id = "Z4", way = "a plain method that breaks Base's declaration, reported to its author", finding = "FT-S3 (rule 26)", expect = :refuse,
 package = raw"""
module MR_PZ4P
export T4
struct T4; a::Int; end
Base.hash(t::T4, h::UInt) = "not a hash"
end
module MR_PZ4
using TraitWorld, ..MR_PZ4P
@enforce_fully_typed @trait_module
export digest4
digest4(t::T4)::UInt = hash(t, UInt(0))
end
""",
 check = (:verdict, :MR_PZ4P))
