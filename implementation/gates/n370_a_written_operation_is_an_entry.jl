# n370 (finding 1106; stage own): the operations `@implement` writes at a member (derive.jl) are methods of the package, and its check reads them, whatever the folder of the library is called.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n370_a_written_operation_is_an_entry.jl
using TraitWorld
module Q
using TraitWorld
@enforce_fully_typed @trait_module
export Amount
struct Amount; n::Int; end
Base.zero(::Type{Amount})::Amount = Amount(0)
Base.zero(a::Amount)::Amount = Amount(0)
Base.:+(a::Amount, b::Amount)::Amount = Amount(a.n + b.n)
Base.:-(a::Amount, b::Amount)::Amount = Amount(a.n - b.n)
@implement Additive Amount
end
const TW = TraitWorld
ms = TW.Bounds.bounds_entries(Q)
written = filter(TW._is_written, ms)
ok = any(m -> m.name === :- && m.nargs == 2, written) && all(v -> v.verdict === :pass, check_bounds(Q).verdicts)
println("n370: ", length(written), " written operations among ", length(ms), " entries: ", ok ? "OK" : "FAILED"); exit(ok ? 0 : 1)
