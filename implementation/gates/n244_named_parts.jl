# Gate (traits §6.3; finding 550; stage s550): a closed type that a method's union names loses its calls to another method, and
# it is said: by a package's own build, by a load where two packages bring it about together, once each; at a membership an
# image activates; under strict mode the package is refused. The forms in one session: TraitWorld's test/named_parts.jl.
# Fails on TraitWorld 0624bcd, which has no such report.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n244_named_parts.jl      (packages and program: ../s550/pkgs, ../s550/prog/loads.jl)
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project()); const D = joinpath(@__DIR__, "..", "s550")
const T = mktempdir()
function run_(strict, pkgs...)
    b = IOBuffer()
    env = ("JULIA_DEPOT_PATH" => join([T; DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$D/pkgs:@stdlib", "JULIA_TW_STRICT" => strict ? "1" : nothing)
    run(pipeline(ignorestatus(addenv(`$J --startup-file=no --project=$P $D/prog/loads.jl $pkgs`, env...)); stdout = b, stderr = b))
    s = String(take!(b)); n = count("would decide it", s)
    return s, n
end
fails = String[]
function row(what, (s, n), want, has...)
    good = n == want && all(h -> occursin(h, s), has)
    println(good ? "PASS " : "FAIL ", what); good || (println("    said $n, wanted $want\n    ", replace(first(rstrip(s), 3000), "\n" => "\n    ")); push!(fails, what))
end
row("a package's own build says it", run_(false, "NPWhole"), 1, "a method at g(::Int64) would decide it")
row("its load does not say it again", run_(false, "NPWhole"), 0)
row("two packages, at the second's load; a membership, at its load", run_(false, "NPOwner", "NPUnion", "NPNumber", "NPMember"), 2,
    "area(::Number) (NPNumber.jl:3) takes Int64 before area(::Union{Int64, Shape}) (NPUnion.jl:3)", "area(1) number, area(Ring(), 1) shape")
row("in another order, once each", run_(false, "NPOwner", "NPMember", "NPNumber", "NPUnion"), 2, "area(::Shape, ::Int64) (NPNumber.jl:4) takes Ring")
row("a method written with the union's package loaded: its build", run_(false, "NPOwner", "NPUnion", "NPBoth"), 1)
row("its load does not say it again", run_(false, "NPOwner", "NPUnion", "NPBoth"), 0, "area(1) real")
rm(joinpath(T, "compiled"); recursive = true, force = true)
row("strict mode: the package is refused", run_(true, "NPWhole"), 1, "module NPWhole is refused under strict mode", "refused:")
row("strict mode: at a load, an error's message", run_(true, "NPOwner", "NPUnion", "NPNumber"), 1, "strict mode: packages loaded together")
isempty(fails) || (println("n244: FAILED: ", join(fails, ", ")); exit(1))
println("n244: OK")
