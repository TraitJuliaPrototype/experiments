# Gate (compiler §10.4; traits §5.10; open issues 342, 347; compiler C-198): in a session, no method-cache entry serves a
# member whose check has not passed, so an entry is never wider than its call at a set's position. `../w336b/prog/cases.jl`,
# each way in a fresh process (`FW{P}`'s check at `Grow` fails, `GW{P}`'s passes); each call below raises the member's
# `ImplementError`, at its first call and again:
#   - reflection, then the call made by dispatch (342): `code_typed`, `which`, `Base.return_types`, `precompile` at
#     `tv(::FW{Int})`, `code_typed` at a nested position (`vecel(::Vector{FW{Int}})`) and at a `@nospecialize` argument
#     (`nsp(::FW{Int})`, where Julia's compileable signature is `Tuple{typeof(nsp), Grow}`): on `next` `1.5` or the
#     assertion's `TypeError`;
#   - a passing member's call first, then the failed member's dynamic call (C-198): `nspwide`, `nspalt`, `boxwide`;
#   - `../w336-review/prog/nsp347.jl nspfirst` (347): no cache entry is made before the failure (on `next` the wide
#     `Tuple{typeof(nsp), Grow}`, made by the top-level block's inference), and none serves FW after it. What it returns is
#     not pinned here: its `1.5` comes from code compiled in the compile whose queue fails the member (finding 352,
#     `../w336b/dbg/thunk.jl`), not from an entry.
#     julia --project=<TraitWorld> n139_member_cache_invariant_session.jl
# project: TraitWorld
const IMPL = normpath(joinpath(@__DIR__, ".."))
const PROG = joinpath(IMPL, "w336b", "prog", "cases.jl")
const P347 = joinpath(IMPL, "w336-review", "prog", "nsp347.jl")
const PROJ = dirname(Base.active_project())
const ERR = r"raised ImplementError: FW\{Int64\} cannot be a member of Grow"
fails = String[]
function line(prog, w, prefix)
    out = read(ignorestatus(pipeline(`$(Base.julia_cmd()) --startup-file=no --project=$PROJ $prog $w`; stderr = stdout)), String)
    l = findfirst(l -> startswith(l, prefix), split(out, '\n'))
    return l === nothing ? "no line: " * first(replace(out, '\n' => ' '), 200) : String(split(out, '\n')[l])
end
for w in ("ct342", "which342", "rt342", "pc342", "ctnest342", "ctnsp342", "nspwide", "boxwide")
    l = line(PROG, w, "cases: $w: ")
    println(first(l, 300))
    length(collect(eachmatch(ERR, l))) >= 2 || push!(fails, "$w did not raise the member's ImplementError twice: $(first(l, 200))")
    occursin(r"\b1\.5\b|TypeError", l) && push!(fails, "$w returned the failed member's 1.5 or the assertion's TypeError")
end
let l = line(PROG, "nspalt", "cases: nspalt: ")
    println(first(l, 300))
    occursin(Regex("nspf " * ERR.pattern), l) || push!(fails, "nspalt: nspf did not raise the member's ImplementError")
    occursin(r"nsp\(GW\(3\)\) dynamic 2;", l) || push!(fails, "nspalt: the passing member's call did not return 2")
    occursin(Regex("nsp\\(FW\\(3\\)\\) dynamic " * ERR.pattern), l) || push!(fails, "nspalt: the failed member's call after a passing one did not raise")
end
let out = read(ignorestatus(pipeline(`$(Base.julia_cmd()) --startup-file=no --project=$PROJ $P347 nspfirst`; stderr = stdout)), String)
    i = findfirst(l -> occursin(r"^variants: nspfirst: (raised|[0-9])", l), split(out, '\n'))   # the result's line
    l = i === nothing ? "no line: " * first(replace(out, '\n' => ' '), 200) : String(split(out, '\n')[i])
    println(first(l, 300))
    occursin(r"entries after none;", l) || push!(fails, "nsp347.jl nspfirst: a cache entry of nsp is live after the failure")
end
isempty(fails) || error("n139_member_cache_invariant_session: " * join(fails, "; "))
println("n139_member_cache_invariant_session: OK")
