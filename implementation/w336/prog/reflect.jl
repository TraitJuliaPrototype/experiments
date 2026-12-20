# w336 (E-687; open issue 342): a call made at top level, as in the REPL, after reflection inferred it: `code_typed` at
# the member's type, then the call itself. The rule (traits §5.10; compiler §10.4): FW's use raises its ImplementError.
#     julia --project=<TraitWorld> reflect.jl [reflect|plain]
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
tv(x::T) where {T <: Grow} = gsz(x)
get(ARGS, 1, "reflect") == "reflect" && code_typed(tv, (FW{Int},))
r = try repr(tv(FW(3))) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 80) end
println("reflect: ", get(ARGS, 1, "reflect"), ": tv(FW(3)) at top level: ", r, "; the answer at FW{Int64}: ",
        let a = get(TraitWorld._CHECKED, (FW{Int64}, Grow), missing); a === missing ? "none" : a === nothing ? "passed" : "failed" end)
