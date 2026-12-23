# Gate (findings 424, 441, 443; compiler §4.8, §9): the variants of n180, each through "no member, a member, ended, a
# member again", beside the task in the older world. Three groups, a process each, since a wrong fold can end the process:
# - `../m424/cases.jl`: the conditions of an application (nested, lower, several and dependent bounds, a `Union` bound and
#   parameter, partial application, a `UnionAll` parameter, aliases, a supertype's bound, a splat, split unions, constant
#   evaluation, the semi-concrete pass, inlining, `new`), each compiled alone and in a `try`;
# - `../m424/pattern.jl`: the other places that answered about a set by an empty meet with no edge: an `invoke` outside its
#   signature, a tuple's assertion; and calls evaluated at compile time with constants that hold a set;
# - `../m424/images.jl`: a package image whose code folded a failed application, an `invoke` and an application that
#   holds, loaded where the membership exists, before it does, and where it has ended.
# On `next` 91711cfeda every group fails.
# project: TraitWorld
#     julia --project=<TraitWorld> n181_applied_bound_variants.jl
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const M = joinpath(@__DIR__, "..", "m424")
const P = dirname(Base.active_project()); const PATTERN = split("fieldtype intersecttuple intersectnt invoke invokemethod jointuple opaqueassert subtypeclosure subtypetuple tupleassert typeunion")
depot = mktempdir(); fails = String[]
function check(name, lines, env, args)
    out = IOBuffer()
    cmd = addenv(`$J --startup-file=no --project=$P $(joinpath(M, args[1])) $(args[2:end])`, env...)
    p = run(pipeline(ignorestatus(cmd); stdout = out, stderr = out)); s = String(take!(out))
    good = count(l -> endswith(l, "right"), split(s, '\n')); ok = success(p) && good == lines && !occursin("WRONG", s)
    println(ok ? "PASS " : "FAIL ", name, ": ", good, " of ", lines, " right", success(p) ? "" : ", exit $(p.exitcode), signal $(p.termsignal)")
    ok || (push!(fails, name); foreach(l -> println("    ", first(l, 200)), first(filter(l -> occursin(r"WRONG|Unreachable|ERROR", l), split(s, '\n')), 6)))
end
include(joinpath(M, "cases.jl"))
check("applications", 2 * length(CASES), (), ["all.jl", "cases"])
check("the pattern", length(PATTERN), (), ["all.jl", "pattern", PATTERN...])
pkg = ("JULIA_DEPOT_PATH" => join([depot; filter(!isempty, DEPOT_PATH)], ":"), "JULIA_LOAD_PATH" => "@:$(joinpath(M, "pkgs")):@stdlib", "JULIA_PKG_OFFLINE" => "true")
for k in ("none", "session", "before", "after", "ended"); check("image, $k", 1, pkg, ["images.jl", k]); end
# Finding 627: an application at a value of one of two types, one of which the bound refuses, in plain code: it raises. (With a set: the cases
# `unionsplit` and `unionsplitmember`.) v1.13.2 fails: the result is known, since only the other type gives one, and the compiler took it for an application that cannot raise.
struct Pl{T<:Integer} end; const BP = Ref(true); pl(x) = (y = BP[] ? x : 1; Pl{typeof(y)})
plain = (try pl("s"); false catch e; e isa TypeError end); println(plain ? "PASS " : "FAIL ", "plain, one of two types refused"); plain || push!(fails, "plain")
isempty(fails) || (println("n181_applied_bound_variants: FAILED: ", join(fails, ", ")); exit(1))
println("n181_applied_bound_variants: OK")
