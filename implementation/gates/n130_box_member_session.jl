# Gate (traits §5.10, §7.7; compiler §7.1, §10.4; open issue 316): in a session, a member whose check fails raises its
# `ImplementError` at every use through the trait, also where the value reaches the operation's call through an explicit
# box or a field typed by the trait; a box at a member whose check passes works and costs what it cost. `../w316/prog/
# ways.jl`, each way in a fresh process: `FW{P}` a member of `Grow` by its pattern whose `gsz` returns a `Float64` where
# `Int` is declared, `GW{P}` one whose check passes.
#   - `boxed`: `gsz(Dynamic{Grow}(FW(n)))`, the box made where its operation is called;
#   - `field`: `gsz(Place(FW(n)).g)`, a value stored in a field typed by the trait and read back;
#   - `passed`: the box made in a function of its own and called in another;
#   - `splitw`: a split over two members through a field, at the member that fails;
#   - `atop`: the box made at a type the code does not know;
#   - each raises the member's `ImplementError`, at its first call and again (on `next` `boxed`, `field` and `splitw`
#     return `1.5`);
#   - the control `goodbox`: `gsz(Dynamic{Grow}(GW(n)))` returns `2`, and its code is `return 2` (the box decided where
#     the code is compiled: nothing allocated, nothing called).
#     julia --project=<TraitWorld> n130_box_member_session.jl
# project: TraitWorld
const IMPL = normpath(joinpath(@__DIR__, ".."))
const PROG = joinpath(IMPL, "w316", "prog", "ways.jl")
const PROJ = dirname(Base.active_project())
fails = String[]
function way(w)
    cmd = addenv(`$(Base.julia_cmd()) --startup-file=no --project=$PROJ $PROG $w`, "W316_TYPED" => "1")
    out = read(ignorestatus(pipeline(cmd; stderr = stdout)), String)
    return out
end
for w in ("boxed", "field", "passed", "splitw", "atop")
    out = way(w)
    l = something(findfirst(l -> startswith(l, "ways: $w: "), split(out, '\n')), 0)
    line = l == 0 ? "" : split(out, '\n')[l]
    println(first(line, 400))
    first_ok = occursin(Regex("\\b$w\\(3\\): raised ImplementError: FW\\{Int64\\} cannot be a member of Grow"), line)
    again_ok = occursin(r"again: raised ImplementError: FW\{Int64\} cannot be a member of Grow", line)
    first_ok || push!(fails, "$w(3) did not raise the member's ImplementError: $(first(something(match(r"\(3\): [^;]*", line), (match = "no line",)).match, 120))")
    again_ok || push!(fails, "$w(3) again did not raise the member's ImplementError")
    occursin(r"\(3\): 1\.5", line) && push!(fails, "$w(3) returned the failed member's 1.5")
end
out = way("goodbox")
lines = split(out, '\n')
l = something(findfirst(l -> startswith(l, "ways: goodbox: "), lines), 0)
t = something(findfirst(l -> startswith(l, "ways: goodbox typed: "), lines), 0)
println(l == 0 ? "no goodbox line" : first(lines[l], 300))
println(t == 0 ? "no goodbox typed line" : first(lines[t], 300))
(l != 0 && occursin("goodbox(3): 2; again: 2;", lines[l])) || push!(fails, "the control goodbox(3) does not return 2")
(t != 0 && occursin(r"CodeInfo\( 1 ─ return 2 \) => Int64", lines[t])) ||
    push!(fails, "the control's code is not `return 2`: the box at a passing member costs more")
isempty(fails) || error("n130_box_member_session: " * join(fails, "; "))
println("n130_box_member_session: OK")
