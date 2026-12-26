# Gate (stage edge, E-996, finding 1009; compiler §3.1, §7.2, §9): n322's rows across package images. EdA holds the rows' declarations; EdU the callers, compiled in its image; EdL the
# events. Loaded in the orders U L (the load of EdL ends the callers) and L U (the callers' image is checked at its load against the later methods). What an image cannot do
# (a method deleted or replaced, a membership taken back) is done in the session after EdU.
# Fails on julia 569d9b62df in both orders.
# project: TraitWorld
include(joinpath(@__DIR__, "..", "edge", "rows.jl"))
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const PR = dirname(Base.active_project()); const T = mktempdir(); const PK = mktempdir()
const TWU = match(r"uuid\s*=\s*\"([^\"]+)\"", read(joinpath(PR, "Project.toml"), String))[1]; const NS = ["EdA", "EdU", "EdL"]
uid(n) = "5b0f1c1e-0000-4000-8000-0000000003c$(findfirst(==(n), NS))"
insession(r) = startswith(r[1], "a method") || endswith(r[1], "taken back")
function pkg(n, deps, row)
    src = join(["module Row$k\n$(row(k, r))\nend" for (k, r) in enumerate(ROWS)], "\n")
    mkpath(joinpath(PK, n, "src")); write(joinpath(PK, n, "src", "$n.jl"), "module $n\nusing $(join(["TraitWorld"; deps], ", "))\n$src\nend\n")
    write(joinpath(PK, n, "Project.toml"), "name = \"$n\"\nuuid = \"$(uid(n))\"\nversion = \"0.1.0\"\n\n[deps]\nTraitWorld = \"$TWU\"\n" * join("$d = \"$(uid(d))\"\n" for d in deps))
end
# the names a later package uses of a row: all it declares
const NAMES = "FX, S1, S2, Other, Grow, Sub, H, HB, HN, seen, warm, gsz, gs2, gs8, gdf"
extra(ds) = join([", $n" for n in ("PX", "HF", "k", "inner") if occursin(Regex("(struct $n\\b|\\b$n\\(x)"), ds)])
use(k, r) = "using TraitWorld; using TraitWorld.BaseTraits: HasProperty; import EdA; import EdA.Row$k: $NAMES$(extra(r[2]))"
pkg("EdA", String[], (k, r) -> join([DECLS, r[2], MEMBERS, occursin("TAKEN", r[2]) ? "@implement Sub FX{Int}" : ""], "\n"))
pkg("EdU", ["EdA"], (k, r) -> join([use(k, r), warm_(r[4]), r[3], "ask() = c(only(Any[$(r[4])]))", "ask()"], "\n"))
pkg("EdL", ["EdA"], (k, r) -> insession(r) ? "" : join([use(k, r), r[6]], "\n"))
cmd(s) = addenv(`$J --startup-file=no --project=$PR -e $s`, "JULIA_DEPOT_PATH" => join([T; DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$PK:@stdlib")
pre = IOBuffer(); success(pipeline(ignorestatus(cmd("using EdA, EdU")); stdout = pre, stderr = pre)) && success(pipeline(ignorestatus(cmd("using EdL")); stdout = pre, stderr = pre)) || (println(first(String(take!(pre)), 4000)); println("n323: the packages do not load"); exit(1))
fails = 0
for order in ("EdU before EdL", "EdL before EdU")
    first_, second = split(order, " before ")
    code = """include($(repr(joinpath(@__DIR__, "..", "edge", "rows.jl"))))
    ask(k) = try Base.invokelatest(getglobal(getglobal(getglobal(Main, :EdU), Symbol(:Row, k)), :ask)) catch e; string(nameof(typeof(e))) end
    using $first_; x = $(first_ == "EdU" ? "[ask(k) for k in eachindex(ROWS)]" : "Any[r[5] for r in ROWS]"); using $second
    for (k, r) in enumerate(ROWS); (startswith(r[1], "a method") || endswith(r[1], "taken back")) && Core.eval(getglobal(EdU, Symbol(:Row, k)), Meta.parse(r[6])); println("ROW|", k, "|", repr(x[k]), "|", repr(ask(k))); end"""
    b = IOBuffer(); p = run(pipeline(ignorestatus(cmd(code)); stdout = b, stderr = b)); s = String(take!(b)); ls = [split(l, "|") for l in split(s, '\n') if startswith(l, "ROW|")]
    success(p) && length(ls) == length(ROWS) || (global fails += 1; println("FAIL ", order, ": ", first(s, 3000)); continue)
    for (k, r) in enumerate(ROWS)
        ok = ls[k][3] == repr(r[5]) && ls[k][4] == repr(r[7]); global fails += !ok
        println(ok ? "PASS " : "FAIL ", order, ": ", rpad(r[1], 32), ls[k][3], " then ", ls[k][4], ok ? "" : "   (want $(repr(r[5])) then $(repr(r[7])))")
    end
end
fails == 0 || (println("n323_code_without_a_dispatch_in_an_image: FAILED: ", fails, " of ", 2 * length(ROWS)); exit(1))
println("n323_code_without_a_dispatch_in_an_image: OK")
