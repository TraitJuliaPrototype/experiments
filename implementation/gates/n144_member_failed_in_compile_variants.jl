# Gate (compiler §10.4; finding 352): the variants of 352 and their controls. A block compiled as a thunk folds what its
# inference resolved, and Julia keeps no edges for a block: whatever the block holds of the failed member, its use raises
# the member's `ImplementError`. `../w352/prog/p352.jl`, each way in a fresh process:
#   - raise, at the first call and again: a specialized method at the set (`thunkspec`), a caller compiled to take the
#     result as inferred (`thunkunboxed`; `next` returns `2.5`), a folded caller (`thunkconst`), a function compiled by
#     dispatch from an interpreted statement (`direct`, `directconst`), a call through `invokelatest` (`latest`), and a
#     package's `__init__` (`init`: two calls, and a compiled block evaluated there);
#   - raise uncaught: the review's `func2` (a loop, then the use, no `try`) called in a compiled block (`thunkfunc2`; on
#     `next` the block prints `1.5`);
#   - the controls, a member whose check passes: `thunkctl`, `directctl` return `2`, and the package's `GW` call `2`.
#     julia --project=<TraitWorld> n144_member_failed_in_compile_variants.jl
# project: TraitWorld
const IMPL = normpath(joinpath(@__DIR__, ".."))
const W = joinpath(IMPL, "w352")
const PROG = joinpath(W, "prog", "p352.jl")
const PROJ = dirname(Base.active_project())
const ERR = r"raised ImplementError: FW\{Int64\} cannot be a member of Grow"
const PERR = r"raised ImplementError: PkgW352\.FW\{Int64\} cannot be a member"   # the package's, cut at 60 characters
fails = String[]
outof(cmd) = (b = IOBuffer(); Base.run(pipeline(ignorestatus(cmd); stdout = b, stderr = b)); String(take!(b)))   # stdout and stderr
line(out, prefix) = (ls = [String(l) for l in split(out, '\n') if startswith(l, prefix)]; isempty(ls) ? "no line: " * first(replace(out, '\n' => ' '), 200) : ls[1])
for w in ("thunkspec", "thunkunboxed", "thunkconst", "direct", "directconst", "latest")
    l = line(outof(`$(Base.julia_cmd()) --startup-file=no --project=$PROJ $PROG $w`), "p352: $w: ")
    println(first(l, 300))
    length(collect(eachmatch(ERR, l))) >= 2 || push!(fails, "$w did not raise the member's ImplementError twice: $(first(l, 200))")
    occursin(r"\b[12]\.5\b", l) && push!(fails, "$w returned a value of the failed member")
end
let out = outof(`$(Base.julia_cmd()) --startup-file=no --project=$PROJ $PROG thunkfunc2`)
    println(first(replace(out, '\n' => ' '), 300))
    occursin("p352: thunkfunc2: ", out) && push!(fails, "thunkfunc2 returned: $(first(line(out, "p352: thunkfunc2: "), 120))")
    occursin(r"ImplementError: FW\{Int64\} cannot be a member of Grow", out) || push!(fails, "thunkfunc2 did not raise the member's ImplementError")
end
for w in ("thunkctl", "directctl")
    l = line(outof(`$(Base.julia_cmd()) --startup-file=no --project=$PROJ $PROG $w`), "p352: $w: ")
    println(first(l, 300))
    occursin(r": 2; again 2", l) || push!(fails, "$w (the passing member) did not return 2 twice: $(first(l, 200))")
end
# the package: written to an image in a depot of this run, then loaded; its __init__ makes the first uses
mktempdir(joinpath(W, "logs")) do d
    pk = joinpath(d, "pkgs"); mkpath(pk)
    cp(joinpath(W, "prog", "pkgs", "PkgW352"), joinpath(pk, "PkgW352"))
    symlink(PROJ, joinpath(pk, "TraitWorld"))
    env = ("JULIA_LOAD_PATH" => pk * ":@stdlib", "JULIA_DEPOT_PATH" => joinpath(d, "depot") * ":" * join(DEPOT_PATH[2:end], ":"))
    outof(addenv(Cmd(`$(Base.julia_cmd()) --startup-file=no -e 'Base.require(Main, :PkgW352)'`; dir = d), env...))
    l = line(outof(addenv(Cmd(`$(Base.julia_cmd()) --startup-file=no $(joinpath(W, "prog", "pkg352.jl"))`; dir = d), env...)), "p352: init: ")
    println(first(l, 400))
    occursin(".ji;", l) || push!(fails, "init: PkgW352 was not loaded from its image")
    length(collect(eachmatch(PERR, l))) >= 5 || push!(fails, "init: a call at the failed member did not raise: $(first(l, 300))")
    occursin(r"; GW 2;", l) || push!(fails, "init: the passing member's call did not return 2")
end
isempty(fails) || error("n144_member_failed_in_compile_variants: " * join(fails, "; "))
println("n144_member_failed_in_compile_variants: OK")
