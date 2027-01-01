# project: TraitWorld
# Gate (compiler §7.1; E-1020, finding 1257): a declared result binds who calls the trait's own package's function, and, at a function of another package, whose package uses the
# trait's. So one source gives one answer, however it is loaded. KnP says, wrongly, that `Vector{Any}` is a `Tbl`, whose `getindex` gives an `Int`. KnQ is a trait module whose
# `pick(v) = v[1]` is asked at Any["a"]: it raises where KnQ's own source says `using KnP`, in any of its modules, and is Julia's "a" where it does not.
using TraitWorld
fails = 0; ok(c, what) = (c || (global fails += 1; println("WRONG ", what)); c)
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const PR = dirname(Base.active_project())
const TWU = match(r"uuid\s*=\s*\"([^\"]+)\"", read(joinpath(PR, "Project.toml"), String))[1]
const NS = ["KnP", "KnQ", "KnX", "KnW", "KnV"]; const UU = Dict(n => "5b0f1c1e-0000-4000-8000-00000000045$i" for (i, n) in enumerate(NS))
function pkg(PK, n, deps, src; pre = "", ext = "", says = isempty(deps) ? "" : "using $(join(deps, ", "))")
    mkpath(joinpath(PK, n, "src")); write(joinpath(PK, n, "src", "$n.jl"), "$(pre)module $n\nusing TraitWorld\n$says\n@trait_module\n$src\nend\n")
    write(joinpath(PK, n, "Project.toml"), "name = \"$n\"\nuuid = \"$(UU[n])\"\nversion = \"0.1.0\"\n\n[deps]\nTraitWorld = \"$TWU\"\n" * join("$d = \"$(UU[d])\"\n" for d in deps) * ext)
end
extension(PK, n, name, src) = (mkpath(joinpath(PK, n, "ext")); write(joinpath(PK, n, "ext", "$name.jl"), src))
weak(d, name) = "\n[weakdeps]\n$d = \"$(UU[d])\"\n\n[extensions]\n$name = \"$d\"\n"
const PSRC = "export Tbl\n@trait Tbl begin\n    Base.getindex(x::Tbl, i::Int)::Int\nend\n@implement Tbl Vector{Any}"
const READ = "pick(v) = v[1]\npick(v, x) = v[1]\nprecompile(pick, (Vector{Any},))"
const PICK = "ans(KnQ.pick, Any[\"a\"]), \" \", ans(KnQ.pick, Any[\"a\"], 1)"
const SRC = "__precompile__(false)\n"
const ROWS = Tuple{String,String,Task}[]
# a folder of packages and a depot of its own for each row, side by side
row(what, want, s, make) = push!(ROWS, (what, want, @async mktempdir() do PK
    make(PK); e = IOBuffer()
    c = addenv(`$J --startup-file=no --project=$PR -e $("ans(f, xs...) = try; repr(Base.invokelatest(f, xs...)); catch e; string(nameof(typeof(e))); end; ld(n) = only(m for (k, m) in Base.loaded_modules if k.name == n); " * s)`,
               "JULIA_DEPOT_PATH" => join([joinpath(PK, "depot"); DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$PK:@stdlib")
    o = read(pipeline(ignorestatus(c); stderr = e), String); s = String(take!(e)); occursin("ERROR", s) ? o * first(s, 1200) : o
end))
p(PK) = pkg(PK, "KnP", [], PSRC)
for x in (String[], ["KnP"]), o in ("KnQ", "KnP, KnQ")
    row("a dependency, $(isempty(x) ? "not " : "")using KnP; using $o", "\"a\" \"a\"", "using $o; print($PICK)", PK -> (p(PK); pkg(PK, "KnX", x, "g() = 1"); pkg(PK, "KnQ", ["KnX"], READ)))
end
for o in ("KnP, KnQ", "KnQ, KnP"), (pre, w) in (("", "its image"), (SRC, "its source"))
    row("from $w, using $o", "\"a\" \"a\"", "using $o; print($PICK)", PK -> (p(PK); pkg(PK, "KnQ", [], READ; pre)))
    for (says, m) in (("using KnP", ""), ("import KnP", ""), ("using KnP: Tbl", ""), ("", "module Sub; using KnP; end\n"))
        row("KnQ says `$says$(chomp(m))`, from $w, using $o", "TypeError TypeError", "using $o; print($PICK)", PK -> (p(PK); pkg(PK, "KnQ", ["KnP"], m * READ; pre, says)))
    end
end
row("asked before `using KnP` and after", "\"a\" \"a\" \"a\" \"a\"", "using KnQ; print($PICK, \" \"); using KnP; print($PICK)", PK -> (p(PK); pkg(PK, "KnQ", [], READ; pre = SRC)))
# an extension of KnW for KnV makes a wrong claim of KnW's type: KnQ, which uses both, never names it
for (w, deps) in (("KnW", ["KnW"]), ("KnW and KnV", ["KnW", "KnV"]))
    row("an extension's trait, KnQ uses $w", "1.5 true", "using KnQ, KnW, KnV; print(ans(KnQ.len, KnW.Wid{KnV.Tag}(1.5)), \" \", Base.get_extension(KnW, :KnWVExt) !== nothing)", PK -> begin
        pkg(PK, "KnW", [], "export Wid\nstruct Wid{T}; n::Any; end\nBase.length(w::Wid) = w.n"; ext = weak("KnV", "KnWVExt")); pkg(PK, "KnV", [], "export Tag\nstruct Tag end")
        extension(PK, "KnW", "KnWVExt", "module KnWVExt\nusing TraitWorld, KnW, KnV\n@trait_module\n@trait Siz begin\n    Base.length(x::Siz)::Int\nend\n@implement Siz KnW.Wid{KnV.Tag}\nend\n")
        pkg(PK, "KnQ", deps, "len(w) = length(w)\nprecompile(len, (KnW.Wid{$(length(deps) == 2 ? "KnV.Tag" : "Int")},))")
    end)
end
# an extension is a package of its own: KnQ's for KnP says `using KnP`, and KnQ does not
row("KnQ's extension for KnP is bound, KnQ is not", "\"a\" \"a\" TypeError", "using KnQ, KnP; print($PICK, \" \", ans(Base.get_extension(KnQ, :KnQPExt).pick, Any[\"a\"]))", PK -> begin
    p(PK); pkg(PK, "KnQ", [], READ; ext = weak("KnP", "KnQPExt")); extension(PK, "KnQ", "KnQPExt", "module KnQPExt\nusing TraitWorld, KnQ, KnP\n@trait_module\n$READ\nend\n")
end)
# an operation the trait's package owns binds every trait code that calls it, handed on too
row("KnP's own operation, handed to KnQ", "TypeError TypeError 1", "using KnP, KnQ; print(ans(KnP.own, KnP.gsz, KnP.Held(1.5)), \" \", ans(KnQ.each, KnP.gsz, KnP.Held(1.5)), \" \", ans(KnQ.each, KnP.gsz, KnP.Held(1)))", PK -> begin
    pkg(PK, "KnP", [], "export Grow, gsz, Held, own\n@trait Grow begin; gsz(x::Grow)::Int; end\nstruct Held; x::Any; end; gsz(h::Held) = h.x\n@implement Grow Held\nown(f, x) = f(x)"); pkg(PK, "KnQ", [], "each(f, x) = f(x)")
end)
# in `Main` the user's own `using` binds the code compiled after it
const S = "module S; using TraitWorld; @trait_module; pick(v) = v[1]; pick(v, x) = v[1]; end; "; const SP = "ans(S.pick, Any[\"a\"]), \" \", ans(S.pick, Any[\"a\"], 1)"
row("Main, `using KnP` first", "TypeError TypeError", S * "using KnP; print($SP)", p)
row("Main, one method run before `using KnP`", "\"a\" \"a\" TypeError", S * "print(ans(S.pick, Any[\"a\"]), \" \"); using KnP; print($SP)", p)
row("Main, KnP loaded by another package", "\"a\" \"a\"", S * "using KnX; ld(\"KnP\"); print($SP)", PK -> (p(PK); pkg(PK, "KnX", ["KnP"], "g() = 1")))
for (what, want, t) in ROWS; r = fetch(t); ok(r == want, "$what: $r, not $want"); get(ENV, "SHOW", "0") == "1" && println(rpad(what, 90), r); end
println(fails == 0 ? "n431_what_a_source_says_binds_it: OK" : "n431_what_a_source_says_binds_it: FAILED: $fails"); fails == 0 || exit(1)
