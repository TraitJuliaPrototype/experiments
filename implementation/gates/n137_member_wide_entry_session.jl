# Gate (compiler §10.4; traits §5.10; open issue 337): in a session, a call that a member's failed check leaves to
# dispatch is served by no cache entry, also where Julia's method cache keeps an entry wider than the call's types: a
# failure ends every live entry the call's types are a subtype of. `../w336/prog/positions.jl`, each way in a fresh
# process (`FW{P}`'s check fails, `GW{P}`'s passes):
#   - `vafw`: `va(xs::Grow...)` at `(FW(n), GW(n))` (on `next` served by `Tuple{typeof(va), FW{Int64}, Vararg{Grow}}`,
#     which inference's method matching made, and returns `1.5`);
#   - `vagw`: the same at `(GW(n), FW(n))` (on `next` served by `Tuple{typeof(va), GW{Int64}, Vararg{Grow}}`: `2`);
#   - `nspw`: `nsp(@nospecialize(x::Grow))` at `FW(n)` (on `next` served by `Tuple{typeof(nsp), Grow}`: the
#     assertion's `TypeError`);
#   - each raises the member's `ImplementError`, at its first call and again.
#     julia --project=<TraitWorld> n137_member_wide_entry_session.jl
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
for w in ("vafw", "vagw", "nspw")
    line = way(w)
    println(first(line, 300))
    occursin(Regex("\\b$w\\(3\\): raised ImplementError: FW\\{Int64\\} cannot be a member of Grow"), line) ||
        push!(fails, "$w(3) did not raise the member's ImplementError: $(first(something(match(r"\(3\): [^;]*", line), (match = "no line",)).match, 120))")
    occursin(r"again: raised ImplementError: FW\{Int64\} cannot be a member of Grow", line) ||
        push!(fails, "$w(3) again did not raise the member's ImplementError")
    occursin(r"\(3\): 1\.5", line) && push!(fails, "$w(3) returned the failed member's 1.5")
end
isempty(fails) || error("n137_member_wide_entry_session: " * join(fails, "; "))
println("n137_member_wide_entry_session: OK")
