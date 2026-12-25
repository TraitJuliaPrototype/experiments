# Gate (stage drops, E-990, findings 941, 942; compiler §4.8): code in a package's image rests on what a lookup dropped. It holds at its own package's load, with
# memberships of the same set in force that it was compiled with, and after later packages whose memberships name other types; and it answers as new code does once a
# package brings the method back, in each order of loading. Packages: DrA the rows of `../drops/rows.jl`, each in a module of its own, and callers; DrU more callers;
# DrF a member `Vector{D3}` of each row's set; DrV on DrF callers compiled with it in force; DrN memberships of other types; DrL the row's later memberships.
# On f62ad2edb9 callers are lost at their own load and after DrN, and two rows answer the fallback.   The random lookups: ../drops/randimg.sh
# project: TraitWorld
include(joinpath(@__DIR__, "..", "drops", "rows.jl"))
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const PR = dirname(Base.active_project()); const T = mktempdir(); const PK = mktempdir()
const TWU = match(r"uuid\s*=\s*\"([^\"]+)\"", read(joinpath(PR, "Project.toml"), String))[1]; const NS = ["DrA", "DrU", "DrF", "DrV", "DrN", "DrL"]
uid(n) = "5b0f1c1e-0000-4000-8000-0000000003b$(findfirst(==(n), NS))"
function pkg(n, deps, row)
    src = join(["module Row$k\nusing TraitWorld\n" * (n == "DrA" ? "" : "import DrA; using DrA.Row$k: AP, D1, D2, D3, N1, Ph, Qh, X, Y, Z, V, f$k, H$k\n") * row(k, r) * "\nend" for (k, r) in enumerate(ROWS)], "\n")
    mkpath(joinpath(PK, n, "src")); write(joinpath(PK, n, "src", "$n.jl"), "module $n\nusing $(join(["TraitWorld"; deps], ", "))\n$src\nend\n")
    write(joinpath(PK, n, "Project.toml"), "name = \"$n\"\nuuid = \"$(uid(n))\"\nversion = \"0.1.0\"\n\n[deps]\nTraitWorld = \"$TWU\"\n" * join("$d = \"$(uid(d))\"\n" for d in deps))
end
imp(es) = join(["@implement $e" for e in es], "\n"); calls(k, r, c) = caller(r, k, c) * "precompile($c$k, (H$k,))"
pkg("DrA", String[], (k, r) -> DECLS * imp(r[4]) * "\n" * decl(r, k) * "\n" * calls(k, r, "c"))
pkg("DrU", ["DrA"], (k, r) -> calls(k, r, "c")); pkg("DrV", ["DrA", "DrF"], (k, r) -> calls(k, r, "c"))
pkg("DrF", ["DrA"], (k, r) -> imp(["X V{D3}"])); pkg("DrN", ["DrA"], (k, r) -> imp(unrelated(r))); pkg("DrL", ["DrA"], (k, r) -> imp(r[5]))
cmd(s) = addenv(`$J --startup-file=no --project=$PR -e $s`, "JULIA_DEPOT_PATH" => join([T; DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$PK:@stdlib")
run(pipeline(cmd("using DrA, DrU, DrV"); stdout = devnull, stderr = devnull)); run(pipeline(cmd("using DrN, DrL"); stdout = devnull, stderr = devnull))
fails = 0; check(what, ok, more) = (ok || (global fails += 1); println(ok ? "PASS " : "FAIL ", what, ok ? "" : ": " * more))
# `!`: every caller loaded so far holds (`!DrV`: DrV's; a caller compiled before DrF may end there, for a new member may be one the method takes); `=`: every caller answers as new code does once DrL is loaded
for steps in ("DrA ! DrU ! DrN ! DrL =", "DrA DrF DrV !DrV DrN !DrV DrL =", "DrA DrN DrF DrV !DrV DrU DrL =", "DrA DrF DrL DrV DrU DrN =", "DrA DrL DrU DrF DrV =")
    code = """include($(repr(joinpath(@__DIR__, "..", "drops", "rows.jl")))); on = String[]
    row(p, k) = getglobal(getglobal(getglobal(Main, Symbol(p)), Symbol(:Row, k)), Symbol(:c, k)); each(g, ps = on) = [string(p, "/", ROWS[k][1]) for p in ps for k in eachindex(ROWS) if !Base.invokelatest(g, p, k)]
    function right(p, k); A = getglobal(getglobal(Main, :DrA), Symbol(:Row, k)); r = ROWS[k]; h = Base.invokelatest(getglobal(A, Symbol(:H, k)), Core.eval(A, Meta.parse(string("(", r[6], ",)")))...); Base.invokelatest(row(p, k), h) == r[7][end]; end
    for s in split($(repr(steps))); if s[1] == '!'; println("holds|", join(each((p, k) -> live(row(p, k)), s == "!" ? on : [s[2:end]]), ", ")); elseif s == "="; println("right|", join(each(right), ", "))
      else Core.eval(Main, Meta.parse("using " * s)); s in ("DrA", "DrU", "DrV") && push!(on, s); end; end"""
    b = IOBuffer(); p = run(pipeline(ignorestatus(cmd(code)); stdout = b, stderr = b)); s = String(take!(b)); ls = filter(l -> occursin(r"^(holds|right)\|", l), split(s, '\n'))
    success(p) && length(ls) == count(x -> x[1] in "!=", split(steps)) || (check(steps, false, first(s, 1500)); continue)
    q = 0; w = split(steps); for (i, x) in enumerate(w); x[1] in "!=" || continue; q += 1; l = split(ls[q], "|")
        check(join(w[1:i-1], " ") * (x[1] == '!' ? ": the code$(x == "!" ? "" : " of " * x[2:end]) holds" : ": the answers"), isempty(l[2]), string(l[2])); end
end
fails == 0 || (println("n311_images_keep_code: FAILED: ", fails); exit(1))
println("n311_images_keep_code: OK")
