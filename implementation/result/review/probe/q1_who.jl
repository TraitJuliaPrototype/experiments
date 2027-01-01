# Question 1: does the same source give the same answer? KnP says, wrongly, that `Vector{Any}` is a `Tbl`, whose `getindex` gives an `Int`. KnQ is a trait module that names neither: `pick(v) = v[1]`, asked at Any["a"].
#   dep     KnQ uses KnX; KnX gains the line `using KnP` (an unrelated dependency); nothing else changes
#   ext     KnQ uses KnW and KnV; an extension of KnW for KnV declares a trait on KnW's type that is wrong; KnQ names no trait
#   src     KnQ says `__precompile__(false)`, so the session loads it from its source
#   main    the same method in `Main`, run before and after `using KnP`; and at a type it has not met before
using TraitWorld
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const PR = dirname(Base.active_project())
const TWU = match(r"uuid\s*=\s*\"([^\"]+)\"", read(joinpath(PR, "Project.toml"), String))[1]
const NS = ["KnP", "KnQ", "KnX", "KnW", "KnV"]; const UU = Dict(n => "5b0f1c1e-0000-4000-8000-00000000043$i" for (i, n) in enumerate(NS))
function pkg(PK, n, deps, src; pre = "", ext = "")
    mkpath(joinpath(PK, n, "src")); write(joinpath(PK, n, "src", "$n.jl"), "$(pre)module $n\nusing $(join(["TraitWorld"; deps], ", "))\n@trait_module\n$src\nend\n")
    write(joinpath(PK, n, "Project.toml"), "name = \"$n\"\nuuid = \"$(UU[n])\"\nversion = \"0.1.0\"\n\n[deps]\nTraitWorld = \"$TWU\"\n" * join("$d = \"$(UU[d])\"\n" for d in deps) * ext)
end
const READ = "pick(v) = v[1]\nprecompile(pick, (Vector{Any},))"
const PSRC = "export Tbl\n@trait Tbl begin\n    Base.getindex(x::Tbl, i::Int)::Int\nend\n@implement Tbl Vector{Any}"
function ask(what, PK, DD, s)
    c = addenv(`$J --startup-file=no --project=$PR -e $("ans(f, xs...) = try; repr(Base.invokelatest(f, xs...)); catch e; string(nameof(typeof(e))); end; " * s)`, "JULIA_DEPOT_PATH" => join([DD; DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$PK:@stdlib")
    e = IOBuffer(); o = read(pipeline(ignorestatus(c); stderr = e), String); s = String(take!(e))
    println(rpad(what, 58), strip(o), occursin("ERROR", s) ? "\n" * first(s, 1500) : "")
end
for (w, x) in ("KnX without `using KnP`" => String[], "KnX with `using KnP`" => ["KnP"])
    PK = mktempdir(); DD = mktempdir()
    pkg(PK, "KnP", [], PSRC); pkg(PK, "KnX", x, "g() = 1"); pkg(PK, "KnQ", ["KnX"], READ)
    ask("dep: $w", PK, DD, "using KnQ; print(ans(KnQ.pick, Any[\"a\"]))")
    ask("dep: $w; the session loads KnP first", PK, DD, "using KnP, KnQ; print(ans(KnQ.pick, Any[\"a\"]))")
end
let PK = mktempdir(), DD = mktempdir()
    pkg(PK, "KnW", [], "export Wid\nstruct Wid{T}; n::Any; end\nBase.length(w::Wid) = w.n"; ext = "\n[weakdeps]\nKnV = \"$(UU["KnV"])\"\n\n[extensions]\nKnWVExt = \"KnV\"\n")
    mkpath(joinpath(PK, "KnW", "ext")); write(joinpath(PK, "KnW", "ext", "KnWVExt.jl"), "module KnWVExt\nusing TraitWorld, KnW, KnV\n@trait_module\n@trait Siz begin\n    Base.length(x::Siz)::Int\nend\n@implement Siz KnW.Wid{KnV.Tag}\nend\n")
    pkg(PK, "KnV", [], "export Tag\nstruct Tag end"); pkg(PK, "KnQ", ["KnW"], "len(w) = length(w)\nprecompile(len, (KnW.Wid{Int},))")
    ask("ext: KnQ uses KnW", PK, DD, "using KnQ, KnW; print(ans(KnQ.len, KnW.Wid{Int}(1.5)))")
    ask("ext: the same, the session loads KnV too", PK, DD, "using KnQ, KnW, KnV; print(ans(KnQ.len, KnW.Wid{only(m for (k, m) in Base.loaded_modules if k.name == \"KnV\").Tag}(1.5)), \" ext \", Base.get_extension(KnW, :KnWVExt) !== nothing)")
    pkg(PK, "KnQ", ["KnW", "KnV"], "len(w) = length(w)\nprecompile(len, (KnW.Wid{KnV.Tag},))")
    ask("ext: KnQ gains `using KnV`", PK, mktempdir(), "using KnQ, KnW; print(ans(KnQ.len, KnW.Wid{only(m for (k, m) in Base.loaded_modules if k.name == \"KnV\").Tag}(1.5)))")
end
for o in ("KnP, KnQ", "KnQ, KnP"), pre in ("", "__precompile__(false)\n")
    PK = mktempdir(); DD = mktempdir(); pkg(PK, "KnP", [], PSRC); pkg(PK, "KnQ", [], "pick(v) = v[1]"; pre)
    ask("src: $(pre == "" ? "from its image" : "from its source"), using $o", PK, DD, "using $o; print(ans(KnQ.pick, Any[\"a\"]))")
    o == "KnQ, KnP" && ask("src: the same, KnQ.pick asked before `using KnP` too", PK, DD, "using KnQ; print(ans(KnQ.pick, Any[\"a\"]), \" \"); using KnP; print(ans(KnQ.pick, Any[\"a\"]))")
end
let PK = mktempdir(), DD = mktempdir()       # an operation the trait's own package owns, called by a package it is handed to
    pkg(PK, "KnP", [], "export Grow, gsz, Held, own\n@trait Grow begin; gsz(x::Grow)::Int; end\nstruct Held; x::Any; end; gsz(h::Held) = h.x\n@implement Grow Held\nown(f, x) = f(x)"); pkg(PK, "KnQ", [], "each(f, x) = f(x)")
    ask("handed: KnP's `own(gsz, x)`, KnQ's `each(gsz, x)`", PK, DD, "using KnP, KnQ; print(ans(KnP.own, KnP.gsz, KnP.Held(1.5)), \" \", ans(KnQ.each, KnP.gsz, KnP.Held(1.5)))")
end
let PK = mktempdir(), DD = mktempdir(); pkg(PK, "KnP", [], PSRC)
    M = "module S; using TraitWorld; @trait_module; pick(v) = v[1]; pick(v, x) = v[1]; end; "
    ask("main: before `using KnP`, after it, after it at a new type", PK, DD, M * "print(ans(S.pick, Any[\"a\"]), \" \"); using KnP; print(ans(S.pick, Any[\"a\"]), \" \", ans(S.pick, Any[\"a\"], 1))")
    ask("main: `using KnP` first", PK, DD, M * "using KnP; print(ans(S.pick, Any[\"a\"]), \" \", ans(S.pick, Any[\"a\"], 1))")
end
