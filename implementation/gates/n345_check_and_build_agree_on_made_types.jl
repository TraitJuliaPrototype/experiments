# Gate (stage memr part B, E-1006, findings 1051, 1053, 1055; compiler §7.6). The check and the build count the types of an object made at a type that is known only when the
# program runs by the same rule. Both accept it where the types of what it holds are listed (`loopspawn2`, `fielddict`, `eachparts`: a value of another part of a tuple is no such type; nor in a plain loop, `eachpair_`, `zipped`), and the
# binary gives what the session gives. Both refuse it, with the object's type, where they are not (`clo8`). The value that the image holds in a global counts, also where an `__init__` assigns the
# global (`initmod`, `inittyped`, `caught`). And where the check says that a call can only raise at a member that the code can make (`vecmember`), it does raise where that member comes (`vecmixed`).
# `settled`: code at the wrapper of a set, which only a round before the members are counted has, makes an object of an unlisted type; that spoils no set.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n345_check_and_build_agree_on_made_types.jl
using Test, TraitWorld
const memr = joinpath(@__DIR__, "..", "memr"); const mem = joinpath(@__DIR__, "..", "mem"); const review = joinpath(mem, "review")
dir = mktempdir()
for f in (joinpath(memr, "made.txt"), joinpath.(review, ("programs1.txt", "programs2.txt", "programs3.txt", "programs4.txt"))...); run(`$(Base.julia_cmd()) --startup-file=no $(joinpath(review, "split.jl")) $f $dir`); end
const both_accept = ("loopspawn2", "fielddict", "eachparts", "eachpair_", "zipped", "settled", "initmod", "inittyped", "caught"); const raises = ("vecmixed", "vecmixed2")
said = withenv("MEM" => "built", "MAXLOG" => "3000") do
    read(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(joinpath(mem, "trim.jl")) $([joinpath(dir, p * ".jl") for p in (both_accept..., raises..., "clo8")])`, String)
end
parts = Dict(first(split(x, ':')) => x for x in split(said, r"^== "m) if !startswith(x, "="))
function check(p)
    m = Module(Symbol(:P_, p)); Core.eval(m, :(using Base; include(x) = Base.include($m, x))); Base.include(m, joinpath(dir, p * ".jl"))
    r = Base.invokelatest(fully_typed, Base.invokelatest(getglobal, m, :main), (Vector{String},))
    return isfullytyped(r), sprint(show, MIME("text/plain"), r)
end
const unlisted = "whose types the build cannot list"
@testset "n345: both accept" begin
    for p in both_accept
        text = get(parts, p, "")
        @test contains(text, "$p: build accepted") && count(r"^   same .*session 0 "m, text) == 2 || (println(p, ": ", first(text, 600)); false)
        ok, why = check(p)
        @test ok || (println(p, ": ", why); false)
    end
end
@testset "n345: both refuse, with the object's type" begin
    text = get(parts, "clo8", "")
    @test contains(text, "clo8: build refused") && contains(text, unlisted) || (println(first(text, 600)); false)
    ok, why = check("clo8")
    @test !ok && contains(why, unlisted) || (println(why); false)
end
@testset "n345: a call that can only raise" begin
    for p in raises
        text = get(parts, p, "")
        @test contains(text, "$p: build refused") || contains(text, r"^   (same|DIFFERENT) .*session 1 "m) || (println(p, ": ", first(text, 600)); false)
        @test !contains(text, r"session 0 ")
        ok, why = check(p)
        @test !ok && contains(why, "sizeof") || (println(why); false)
    end
end
println("n345_check_and_build_agree_on_made_types: OK")
