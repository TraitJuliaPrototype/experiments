# The review's base package (FT-L, the load's cut): sets of an earlier image and methods at them.
module RD
using Traits
@trait RX
g(::RX) = :rx              # the only method of g: it carries the fast path METHOD_SIG_LATEST_ONLY
@trait RY
k(x) = :any                # a control as P6: k(::RY) meets k(::Any), so it carries no fast path
k(::RY) = :ry
vb(::Vector{T}, ::T) where {T} = :vb   # a method whose variable another argument binds, the only one of vb
@trait RX3                 # R6: P6's case with the set's method the only method of its function
g3(::RX3) = :rx3
@trait RX8                 # R8: as RX3; the member's own method is no fast path of its own
g8(::RX8) = :rx8
vb9(::Vector{T}, ::T) where {T} = :vb   # R9: as vb, for RA9's set
@trait RXa                 # R10: a method at the set that a member's own method meets ambiguously
ga(::RXa, ::Int) = :set
@trait RXn                 # R11: a method at the set compiled without specializing, so its cache entry can be at RXn
gn(x) = :any
gn(@nospecialize(x::RXn)) = :rxn
struct OldN end           # joins RXn in RDn: a membership declared here would clear vb9's fast path in RD's image (R9)
@trait RP                  # R12a: two sets, a method at each; a type that joins both makes them meet
@trait RQ
h2(::RP) = :p
h2(::RQ) = :q
@trait RP3                 # R12b: a set whose method an image's set, joining it, meets
h3(::RP3) = :p3
end
