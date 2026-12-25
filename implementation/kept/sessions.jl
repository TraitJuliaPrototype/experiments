# sessions.jl: what the gates of kept results share: a depot and a copy of the package Keeps of their own, and sessions that keep
# what their checks leave (the gates' runner turns the store off)
using Test
const keeps_root = mktempdir()
const keeps_depot = mkpath(joinpath(keeps_root, "depot"))
const keeps_checks = joinpath(keeps_depot, "compiled", "v$(VERSION.major).$(VERSION.minor)", "checks")
const keeps_source = joinpath(keeps_root, "Keeps", "src", "Keeps.jl")
cp(joinpath(@__DIR__, "pkgs", "Keeps"), joinpath(keeps_root, "Keeps"))
chmod(joinpath(keeps_root, "Keeps"), 0o755; recursive = true)
const LIMIT = 300            # (seconds: a question that does not end is a failure)
function session(args...; env...)
    e = merge(copy(ENV), Dict("JULIA_LOAD_PATH" => "@:$keeps_root:@stdlib", "JULIA_DEPOT_PATH" => join([keeps_depot; DEPOT_PATH], ':'), (string(k) => string(v) for (k, v) in env)...))
    delete!(e, "JULIA_SESSION_STORE")
    out, err = IOBuffer(), IOBuffer()
    p = run(pipeline(ignorestatus(setenv(`timeout -s KILL $LIMIT $(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(collect(args))`, e)); stdin = devnull, stdout = out, stderr = err))
    s = String(take!(out))
    success(p) || println("FAILED: ", args, "\n", s, String(take!(err)))
    return s
end
const cases = joinpath(@__DIR__, "cases.jl")
# A question of `cases.jl` asked by two processes, as a session does and from nothing (sides.jl): "same" or "DIFFERENT", the verdicts, and what the first says of
# itself. (A rule taken out, BREAK, is taken out of the first)
function both(args...; env...)
    (k, n) = asyncmap(side -> session(args...; SIDE = side, (side == "never" ? (; BREAK = "") : (;))..., env...), ("keep", "never"))
    mine(s) = join(filter(!startswith("#"), split(s, '\n')), '\n')
    verdicts(s) = join((m[1] for m in eachmatch(r"^\w+: (accepted|refused)$"m, s)), " ")
    notes = join((m[1] for m in eachmatch(r"^# (.*)$"m, k)), "; ")
    same = mine(k) == mine(n) && verdicts(k) != ""
    same || println("---- ", join(args[2:end], " "), ", kept\n", k, "---- from nothing\n", n)
    return rstrip(string(same ? "same " : "DIFFERENT ", verdicts(k), same ? "" : " | " * verdicts(n), " ", notes)), k
end
# a session whose checks leave their code, until its image is written
function write_checks(what = "write")
    s = session(cases, what, "")
    timedwait(() -> isdir(keeps_checks) && !any(startswith("writer.p"), readdir(keeps_checks)) && any(endswith(".so"), readdir(keeps_checks)), 120) === :ok ||
        println("no image written: ", s, isdir(keeps_checks) ? readdir(keeps_checks) : "", isfile(joinpath(keeps_checks, "writer.log")) ? read(joinpath(keeps_checks, "writer.log"), String) : "")
    return s
end
