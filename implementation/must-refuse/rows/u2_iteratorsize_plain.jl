# U2 (the review of FT-T1; traits §10.6, §6.8, rule 10): a plain package's method of Base's declared constructor
# `IteratorSize(::Type)` outside its union (a `Symbol`, a common slip: the type `Base.HasLength` in place of its
# instance). Rule 10's verdict in the plain module: reported, not within.
(id = "U2", way = "a plain method of IteratorSize(::Type) outside the declared union, reported", finding = "FT-T1 review", expect = :refuse,
 package = raw"""
module MR_PU2P
export WU2
struct WU2; end
Base.iterate(::WU2, s = 1) = s > 2 ? nothing : (s, s + 1)
Base.IteratorSize(::Type{WU2}) = Base.HasLength
end
""",
 check = (:verdict, :MR_PU2P))
