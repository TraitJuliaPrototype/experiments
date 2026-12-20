# Gate (traits §5.10, §16; compiler §10.4; open issue 336): in a session, a member whose check fails raises its
# `ImplementError` where it reaches a method at the set through a composite position of the method's signature: the
# members a call's match rests on are noted at any depth of the signature, not only where a position is the set itself.
# `../w336/prog/positions.jl`, each way in a fresh process: `FW{P}` a member of `Grow` by its pattern whose `gsz` returns
# a `Float64` where `Int` is declared, `GW{P}` one whose check passes.
#   - `uarg`: `ug(x::Union{Nothing, Grow})` at `FW(n)`;
#   - `ufield`, `tfield`: a struct's field typed `Union{Nothing, Grow}` or `Tuple{Grow, Int}`, filled by its default
#     constructor and read back;
#   - `vecw`: `vecel(v::Vector{<:Grow})` at `[FW(n)]`; `nested`: `nestel(v::Vector{<:Tuple{Grow, Int}})`;
#   - each raises the member's `ImplementError`, at its first call and again (on `next` each returns `1.5`, its code
#     `return 1.5`, the member never noted);
#   - the controls: `good`, `GW` through every way, returns `(2, 2, 2, 2, 2, 2, 2)`; `plainpos`, `pp(x::Grow, y)` at
#     `(GW(n), [FW(n)])`, returns `2`: a member at a place the signature does not type by the set is not asked.
#     julia --project=<TraitWorld> n136_member_composite_session.jl
# project: TraitWorld
const IMPL = normpath(joinpath(@__DIR__, ".."))
const PROG = joinpath(IMPL, "w336", "prog", "positions.jl")
const PROJ = dirname(Base.active_project())
fails = String[]
function way(w)
    out = read(ignorestatus(pipeline(`$(Base.julia_cmd()) --startup-file=no --project=$PROJ $PROG $w`; stderr = stdout)), String)
    l = something(findfirst(l -> startswith(l, "positions: $w: "), split(out, '\n')), 0)
    return l == 0 ? "no line: " * first(replace(out, '\n' => ' '), 200) : String(split(out, '\n')[l])
end
for w in ("uarg", "ufield", "tfield", "vecw", "nested")
    line = way(w)
    println(first(line, 300))
    occursin(Regex("\\b$w\\(3\\): raised ImplementError: FW\\{Int64\\} cannot be a member of Grow"), line) ||
        push!(fails, "$w(3) did not raise the member's ImplementError: $(first(something(match(r"\(3\): [^;]*", line), (match = "no line",)).match, 120))")
    occursin(r"again: raised ImplementError: FW\{Int64\} cannot be a member of Grow", line) ||
        push!(fails, "$w(3) again did not raise the member's ImplementError")
    occursin(r"\(3\): 1\.5", line) && push!(fails, "$w(3) returned the failed member's 1.5")
end
line = way("good")
println(first(line, 300))
occursin("good(3): (2, 2, 2, 2, 2, 2, 2); again: (2, 2, 2, 2, 2, 2, 2);", line) ||
    push!(fails, "the control good(3) does not return GW's 2 through every way")
line = way("plainpos")
println(first(line, 300))
occursin("plainpos(3): 2; again: 2;", line) || push!(fails, "the control plainpos(3) does not return 2")
occursin("the answer at FW{Int64}: none", line) || push!(fails, "plainpos asked FW at a place the signature does not type by the set")
isempty(fails) || error("n136_member_composite_session: " * join(fails, "; "))
println("n136_member_composite_session: OK")
