# Gate (compiler §10.4; traits §5.10; finding 352): code compiled in the compile whose queue fails a member never runs. A
# member whose check fails is never used through the trait; its use raises its `ImplementError`, in the statement that
# compiled it and in every later one. `../w352/prog/p352.jl`, each way in a fresh process (`FW{P}`'s check at `Grow`
# fails; `nsp(@nospecialize(x::Grow))` is inferred `Int64`):
#   - a top-level block with a loop (compiled as a thunk, inferred before it runs) whose first use of FW is in the block:
#     `thunk`, `thunkfunc` (the review's `func`), and `second` (the block, then an interpreted statement, then a second
#     compiled block). On `next` the block returns the failed member's `1.5`, first call and again;
#   - the review's `../w336-review/prog/nsp347.jl nspfirst`: on `next` `1.5`, again `1.5`.
#     julia --project=<TraitWorld> n142_member_failed_in_compile_session.jl
# project: TraitWorld
const IMPL = normpath(joinpath(@__DIR__, ".."))
const PROG = joinpath(IMPL, "w352", "prog", "p352.jl")
const P347 = joinpath(IMPL, "w336-review", "prog", "nsp347.jl")
const PROJ = dirname(Base.active_project())
const ERR = r"raised ImplementError: FW\{Int64\} cannot be a member of Grow"
fails = String[]
run(prog, w) = read(ignorestatus(pipeline(`$(Base.julia_cmd()) --startup-file=no --project=$PROJ $prog $w`; stderr = stdout)), String)
lines(out, prefix) = [String(l) for l in split(out, '\n') if startswith(l, prefix)]
for w in ("thunk", "thunkfunc")
    ls = lines(run(PROG, w), "p352: $w: ")
    l = isempty(ls) ? "no line" : ls[1]
    println(first(l, 300))
    length(collect(eachmatch(ERR, l))) >= 2 || push!(fails, "$w did not raise the member's ImplementError twice: $(first(l, 200))")
    occursin(r"\b1\.5\b", l) && push!(fails, "$w returned the failed member's 1.5")
end
let ls = lines(run(PROG, "second"), "p352: second: ")
    println.(first.(ls, 300))
    length(ls) == 3 || push!(fails, "second: $(length(ls)) lines, not 3")
    all(l -> occursin(ERR, l) && !occursin(r"\b1\.5\b", l), ls) || push!(fails, "second: a statement returned 1.5 or did not raise")
end
let ls = filter(l -> occursin(r"^variants: nspfirst: (raised|[0-9])", l), split(run(P347, "nspfirst"), '\n'))
    l = isempty(ls) ? "no line" : String(ls[1])
    println(first(l, 300))
    occursin(Regex("^variants: nspfirst: " * ERR.pattern), l) || push!(fails, "nsp347.jl nspfirst did not raise the member's ImplementError")
    occursin(Regex("again: " * ERR.pattern), l) || push!(fails, "nsp347.jl nspfirst: the call again did not raise")
end
isempty(fails) || error("n142_member_failed_in_compile_session: " * join(fails, "; "))
println("n142_member_failed_in_compile_session: OK")
