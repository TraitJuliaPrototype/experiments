# Gate (traits §12.2, rule 17; finding 609; stage s550): two packages' methods tie, and a third, fully typed package that loads
# both breaks the tie from its image: no pirate, whether it is loaded before or after code compiled with "ambiguous"; the
# report is quiet once the tie is broken. A second package that breaks the same tie is said at its load; one built without
# the tie is a pirate as before. The forms in one session: TraitWorld's test/ties.jl.
# Fails on TraitWorld 0624bcd, where the breaking package is refused.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n245_ties_by_images.jl      (packages and program: ../s550/pkgs, ../s550/prog/tieloads.jl)
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project()); const D = joinpath(@__DIR__, "..", "s550")
const T = mktempdir()
function run_(pkgs...)
    b = IOBuffer(); env = ("JULIA_DEPOT_PATH" => join([T; DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$D/pkgs:@stdlib")
    run(pipeline(ignorestatus(addenv(`$J --startup-file=no --project=$P $D/prog/tieloads.jl $pkgs`, env...)); stdout = b, stderr = b))
    return String(take!(b))
end
fails = String[]
function row(what, s, has, hasnot)
    good = all(h -> occursin(h, s), has) && !any(h -> occursin(h, s), hasnot)
    println(good ? "PASS " : "FAIL ", what); good || (println("    ", replace(first(rstrip(s), 3000), "\n" => "\n    ")); push!(fails, what))
end
foreach(p -> run_(p), ("TBGlue1", "TBGlue2", "TBUser", "TBEarly"))          # the builds
const FOUR = ("TBCore", "TBDiag", "TBTypes", "TBSparse")
const RULE17, WHO, PIRATE = "an ambiguity between two packages", "Any module that loads both may define that method", "a pirate ended"
row("the tie is reported, with who may break it", run_(FOUR..., "@call"), [RULE17, WHO, "gram at the tie: ambiguous"], [PIRATE])
row("the breaking package after code compiled with the tie", run_(FOUR..., "TBUser", "@call", "TBGlue1"),
    ["   gram at the tie: ambiguous", "\ngram at the tie: 7.0", "own code: 7.0"], [PIRATE, "refused"])
row("the breaking package alone: nothing to report", run_("TBGlue1"), ["\ngram at the tie: 7.0"], [RULE17, PIRATE, "refused"])
row("the breaking package before an image compiled with the tie", run_("TBGlue1", "TBUser"), ["own code: 7.0"], [RULE17, PIRATE, "refused"])
row("two packages break it", run_("TBGlue1", "TBGlue2"), ["mul(::DiagA, ::SparseB) of TBGlue2 (TBGlue2.jl:6) replaces that of TBGlue1", "101.0"], ["refused"])
row("built without the tie, a pirate as before", run_("TBCore", "TBDiag", "TBTypes", "@call", "TBEarly"), [PIRATE], ["refused"])
row("the same, fully typed: refused", run_("TBEarlyT"), ["OwnershipError", "refused:"], ["replaces"])
isempty(fails) || (println("n245: FAILED: ", join(fails, ", ")); exit(1))
println("n245: OK")
