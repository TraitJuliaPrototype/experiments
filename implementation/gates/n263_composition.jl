# Gate (findings 711, 712, 716, 725; stage chk3): fully typed packages that pass alone compose. A method of a trait's operation at a type that is a member, by
# whosever declaration, is held to the contract where it is defined, whichever package came first; no other package's verdict asks for it; and what a
# package's check named is settled at the types by the consumer's. Chosen cases of ../chk3's twins, each a session of its own (../chk3/load.jl).
# project: TraitWorld
#     julia --project=<TraitWorld tree> n263_composition.jl
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project()); const D = abspath(joinpath(@__DIR__, ".."))
# (the file, the case, the order, who is refused: "" none, and the call runs and builds)
const CASES = [("mine", "it-result/loop", "W,L,X", "L"), ("mine", "it-result/loop", "W,X,L", "L"), ("mine", "it-some/any", "W,X,L", "L"), ("mine", "it-newstate/loop", "W,L,X", "L"),
    ("mine", "it-newstate/box", "W,X,L", "L"), ("mine", "it-newstate-half/box", "W,L,X", "L"), ("mine", "it-right-both/any", "W,L,X", ""), ("mine", "it-right-both/any", "W,X,L", ""),
    ("mine", "full:scaled-part/open", "W,X,L", "L"), ("mine", "full:default-wrong/bound", "W,L,X", "L"), ("mine", "full:unit-wrong/bound", "W,L,X", "L"), ("mine", "full:unit-right/bound", "W,X,L", ""),
    ("mine", "eltype", "W,L,X", "L"), ("mine", "eltype-right", "W,X,L", ""), ("mine", "traits-owner-wrong", "W,T,X,L", "L"), ("mine", "traits-owner-right", "W,T,L,X", ""),
    ("mine", "traits-owner-bare", "W,T,X", ""), ("mine", "own-iterate", "W,X", "W"), ("mine", "undecl-addsum", "W,L", "U"), ("mine", "undecl-addsum-right", "L,W", ""),
    ("settle", "no-isless", "L,W", "U"), ("settle", "isless", "W,L", ""), ("settle", "through", "W,X,L", "U"), ("settle", "through-right", "L,W,X", ""),
    ("settle", "julias-nothing", "W", "U"), ("settle", "julias-string", "W", ""), ("many2", "r2-undecl-later-right", "W,X,L", "")]      # (W states each result, and the last adds a method within what it states: `f::Callable{A, S}` is a place of the trait, not of its two kept forms)
path(f) = f in ("mine", "settle") ? "$D/chk3/$f.jl" : "$D/chk2-review/$f.jl"
rs = asyncmap(CASES; ntasks = 4) do (f, n, o, who)
    b = IOBuffer(); c = addenv(`$J --startup-file=no --project=$P $D/chk3/load.jl $(path(f)) $n $o`, "JULIA_LOAD_PATH" => "@:$D/ne10/prefs-on:@stdlib")
    run(pipeline(ignorestatus(c); stdout = b, stderr = devnull))
    x = split(last(split(chomp(String(take!(b))), '\n')), '\t')
    length(x) >= 9 || return "no answer: $(join(x, " ")[1:min(end, 300)])"
    ref = String[m[1] for m in eachmatch(r"(?:^| ## )(\w+) REFUSED", x[4])]
    startswith(x[7], "U REFUSED") && push!(ref, "U")
    good = who == "" ? isempty(ref) && startswith(x[8], "returns") && startswith(x[9], "BUILD builds") : who == "U" ? ref == ["U"] : who in ref
    return good ? "" : "refused: $(join(ref, ", ")); $(first(x[8], 120)); $(first(x[9], 80)); $(first(x[4], 600))"
end
bad = [(c, r) for (c, r) in zip(CASES, rs) if r != ""]
foreach(((c, r),) -> println("FAIL ", join(c, " "), ": ", r), bad)
isempty(bad) || (println("n263: FAILED ($(length(bad)) of $(length(CASES)))"); exit(1))
println("n263: OK ($(length(CASES)) cases)")
