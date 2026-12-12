# X17 (the review of FT-S1): another (plain) module adds a constructor method for the package's internal type after its
# end; `_package_check_edit` runs only where the new method's module is in a fully typed mode, and reads that module.
# (Earlier forms called the exported `Box17(x)` and `Box17{T}(x)`, which rule 14 refuses for its own reason, on the
# current heads too: `logs/rows-fts1-r1.log`, `logs/rows-fts1-r2.log`.)
(id = "X17", way = "another module adds a constructor of the package's type after the end", finding = "FT-S1 review (S7: a plain module's pirate after the end is reported to it, the package not named at fault)", expect = :report, report = "MR_PX17b answers for it",
 package = raw"""
module MR_PX17
using TraitWorld
@enforce_fully_typed @trait_module
export boxit
struct Box17{T}; v::T; end
unbox(b::Box17) = b.v
function boxit(x::T)::T where {T}
    return unbox(Box17{T}(x))
end
end
""",
 after = raw"""
module MR_PX17b; import ..MR_PX17; (::Type{MR_PX17.Box17{Int}})(x::Int) = "an int"; end
""",
 program = raw"""
module MR_ProgX17; using ..MR_PX17; main(args::Vector{String}) = boxit(length(args)); end
""",
 check = (:fully_typed, :MR_ProgX17))
