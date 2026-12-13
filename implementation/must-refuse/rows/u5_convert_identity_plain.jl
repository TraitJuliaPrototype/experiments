# U5 (the review of FT-T1; traits §10.6, rule 10, Z4's case at `convert`): a plain package's method within the identity's
# declaration that returns another type. Rule 10's verdict in the plain module: reported.
(id = "U5", way = "a plain convert(::Type{Foo}, ::Foo) returning another type, reported", finding = "FT-T1 review", expect = :refuse,
 package = raw"""
module MR_PU5P
export FooU5, BarU5
struct FooU5; end
struct BarU5; end
Base.convert(::Type{FooU5}, x::FooU5) = BarU5()
end
""",
 check = (:verdict, :MR_PU5P))
