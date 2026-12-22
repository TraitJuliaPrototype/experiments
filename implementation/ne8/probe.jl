# ne8 (E-720): one case of the probe table, in a process of its own, over the packages of pkgs/ loaded from their images.
#     julia --project=<env> probe.jl <case>
# Each case loads its packages, does what the case says, and defines a module in `@enforce_fully_typed` whose entry calls
# the loaded package's function; the line says whether the module was accepted, and why not.
using TraitWorld
const BOUNDS = isdefined(TraitWorld, :Bounds) ? TraitWorld.Bounds : nothing
first1(e) = (s = replace(sprint(showerror, e), r"\s+" => " "); first(s, 520))
function down(what, uses, body; n = :D)
    src = "module $n\nusing TraitWorld, $uses\n@enforce_fully_typed @trait_module\nexport d\n$body\nend\n"
    r = try include_string(Main, src); "ACCEPTED" catch e; e isa LoadError && (e = e.error); "REFUSED  " * first1(e) end
    again = BOUNDS === nothing || !isdefined(BOUNDS, :RECHECKED) ? "" : " [entries checked again: $(BOUNDS.RECHECKED[])]"
    println("case ", rpad(CASE, 12), " | ", what, " | ", r, again)
end
ev(s) = try include_string(Main, s) catch e; e isa LoadError && (e = e.error); println("  (the statement raised: ", first1(e), ")") end
const CASE = ARGS[1]
const PICK = "d(x::Int)::Int = pick(x) + 1"
const INC = "d(x::Int)::Int = inc(x) + 1"
const PERM = "d(x::Int)::Bool = perm([x])"
const KIND = "d(x::Int)::Int = kind(x) + 1"
const HASHED = "d(x::Int)::UInt = hashed(x)"
const CASES = Dict(
    # the verdict holds
    "pass" => () -> (@eval using KP; down("KP's entries, no later method", "KP", "d(x::Int)::Int = pick(x) + inc(x) + kind(x)")),
    "residual" => () -> (@eval using KP; down("the entry with a residual", "KP", "d(x::Int)::UInt = ident(x)")),
    "twolevel" => () -> (@eval using KD; down("KD's entry, whose pass rests on KP's", "KD", "d(x::Int)::Int = viakp(x)")),
    "unrelated" => () -> (@eval using KP; ev("module U; f(x) = 1; struct UT end; Base.length(::UT) = 1; end"); down("after unrelated definitions", "KP", PICK)),
    # what no pass covers
    "hidden" => () -> (@eval using KP; down("a method KP's check did not read", "KP", "d(x::Int)::Int = KP.hidden(x)")),
    "failed" => () -> (@eval using KW; down("a package its check refused (warn mode)", "KW", "d(x::Int)::Int = fine(x)")),
    "never" => () -> (@eval using KN; down("a package never checked", "KN", "d(x::Int)::Int = plain(x)")),
    # a later method, by the session
    "sessbad" => () -> (@eval using KP; ev("KP.helper(x::Int) = \"an int\""); down("the session's method breaks pick", "KP", PICK)),
    "sessbadinc" => () -> (@eval using KP; ev("KP.helper(x::Int) = \"an int\""); down("the same, and an entry it does not touch", "KP", INC)),
    "sesskind" => () -> (@eval using KP; ev("KP.classify(x::Int) = \"an int\""); down("the session's method breaks kind", "KP", KIND)),
    "sessfine" => () -> (@eval using KP; ev("KP.classify(x::Int) = 2"); down("the session's method, kind still passes", "KP", KIND)),
    "redefine" => () -> (@eval using KP; ev("@eval KP helper(x) = 1"); down("the session redefines helper", "KP", PICK)),
    "delete" => () -> (@eval using KP; ev("Base.delete_method(only(methods(KP.helper)))"); down("the session deletes helper's method", "KP", PICK)),
    "own" => () -> (@eval using KP; ev("module O; using KP; import KP: inc; inc(x::String) = x; end"); down("a later method of the entry's own function, called", "KP", "d(x::String)::String = inc(x)")),
    "constant" => () -> (@eval using KP; ev("@eval KP const STEP = \"a step\""); down("the session replaces a constant stepped reads", "KP", "d(x::Int)::Int = stepped(x)")),
    "twice" => () -> (@eval using KP; down("before the later method", "KP", PICK); ev("KP.helper(x::Int) = \"an int\""); down("after it, in the same process", "KP", PICK; n = :D2)),
    # a later method, by another package's image
    "pkgbad" => () -> (@eval using KP, KOBad; down("a loaded package's method breaks pick", "KP", PICK)),
    "pkgfine" => () -> (@eval using KP, KOFine; down("a loaded package's method, kind still passes", "KP", KIND)),
    "hash" => () -> (@eval using KP, KHash; down("a loaded package's hash at its type", "KP, KHash", "d(x::Int)::UInt = hashed(HT(x))")),
    "resfine" => () -> (@eval using KP, KHash; down("a loaded package's objectid, a UInt", "KP", "d(x::Int)::UInt = ident(x)")),
    "resbad" => () -> (@eval using KP, KHashBad; down("a loaded package's objectid that is no UInt", "KP", "d(x::Int)::UInt = ident(x)")),
    "kdeq" => () -> (@eval using KDEq; println("case kdeq | a dependent package whose type joins Equatable | LOADED ", Base.invokelatest(() -> Base.invokelatest(getglobal, Main, :KDEq).viasame(1, 1)))),
    "member" => () -> (@eval using KDEq; down("KP.same at a member another package declared", "KP, KDEq", "d(x::Int)::Bool = viasame(x, x) && same(x, x)")),
    "changed" => () -> (@eval using KVUser; down("a package whose dependency's source may have changed", "KVUser", "d(x::Int)::Int = viastep(x)")),
    "edit" => () -> (@eval using KEdit; down("a submodule an edit in its package's image broke", "KEdit", "d(x::Int)::Int = KEdit.Inner.kind2(x)")),
    "editfine" => () -> (@eval using KEditFine; down("the same, the edit passes", "KEditFine", "d(x::Int)::Int = KEditFine.Inner.kind2(x)")),
    "hashbad" => () -> (@eval using KP, KHashBad; down("a loaded package's hash that is no UInt", "KP", HASHED)),
    "deep" => () -> (@eval using KP, KSum; down("a loaded package's method inside Julia's isperm", "KP", PERM)),
    "deepfirst" => () -> (@eval using KSum; @eval using KP; down("the same, loaded before KP", "KP", PERM)),
    "cofirst" => () -> (@eval using KCo; @eval using KC2; down("KC.gen's method from KCo, loaded before KC2", "KC2", "d(x::Int)::Int = viagen(x)")),
    "colast" => () -> (@eval using KC2; @eval using KCo; down("KC.gen's method from KCo, loaded after KC2", "KC2", "d(x::Int)::Int = viagen(x)")),
    "conone" => () -> (@eval using KC2; down("KC2 without KCo", "KC2", "d(x::Int)::Int = viagen(x)")),
    "binding" => () -> (@eval using KC, KC2; ev("@eval KC const TAG = \"a tag\""); down("the session replaces a constant KC.tag returns, which KC2's viatag rests on", "KC2", "d(x::Int)::Int = viagen(x)")),
    "bindnone" => () -> (@eval using KC2; down("KC2.viatag, the constant as it was", "KC2", "d(x::Int)::Int = viatag(x)")),
    "twobad" => () -> (@eval using KD, KOBad; down("KD's entry, KP's pass ended", "KD", "d(x::Int)::Int = viakp(x)")),
    # an extension
    "ext" => () -> (@eval using KE, KTrig; down("KE's own method, its extension loaded", "KE", "d(x::Int)::Int = size1(x)")),
    "extmeth" => () -> (@eval using KE, KTrig; down("the refused extension's method", "KE, KTrig", "d(x::Int)::Int = size1(TT(x))")),
    "forward" => () -> (@eval using KFwd; down("globals named before their definition", "KFwd", "d(x::Int)::Int = idx(mk(x))")),
    "constcall" => () -> (@eval using KCst; down("a call at a constant", "KCst", "d(x::Int)::Int = five(x)")),
    "constbad" => () -> (@eval using KCst; ev("KCst.KB.k(x::Int) = \"a string\""); down("a later method only the call at the constant reaches", "KCst", "d(x::Int)::Int = five(x)")),
    "basedefs" => () -> (@eval using KSpr; down("an entry on the printing of a Vector, the process's first check", "KSpr", "d(x::Int)::Int = text(x)"); down("the same, its second check", "KSpr", "d(x::Int)::Int = text(x)"; n = :D2)),
    "extarg" => () -> (@eval using KE, KTrig; down("the refused extension's passing method, no other obligation", "KE, KTrig", "d(x::TT)::Int = size1(x)")),
    "extargbad" => () -> (@eval using KE, KTrig; down("the refused extension's refused method", "KE, KTrig", "d(x::TU)::Int = size1(x)")),
    "extfine" => () -> (@eval using KE, KTrig2; down("a passing extension's method", "KE, KTrig2", "d(x::TV)::Int = size1(x)")),
    "twosuba" => () -> (@eval using KTwo; down("the first of two checked submodules", "KTwo", "d(x::Int)::Int = KTwo.A.fa(x)")),
    "twosubb" => () -> (@eval using KTwo; down("the second", "KTwo", "d(x::Int)::Int = KTwo.B.fb(x)")),
    "extnone" => () -> (@eval using KE; down("KE without its extension", "KE", "d(x::Int)::Int = size1(x)")),
    # a package that takes the image's verdict while it is written
    "kdtype" => () -> (@eval using KDType; println("case kdtype | a dependent package with its own hash | LOADED ", Base.invokelatest(() -> Base.invokelatest(getglobal, Main, :KDType).viahash(1) isa UInt))),
    "kdpir" => () -> (try @eval using KDPir; println("case kdpir | a dependent package that breaks hashed at its type | LOADED") catch e; println("case kdpir | a dependent package that breaks hashed at its type | REFUSED") end),
    "kdhid" => () -> (try @eval using KDHid; println("case kdhid | a dependent package that calls hidden | LOADED") catch e; println("case kdhid | a dependent package that calls hidden | REFUSED") end),
)
if CASE == "list"
    println(join(sort!(filter(!=("changed"), collect(keys(CASES)))), " "))
else
    t = time()
    Base.invokelatest(CASES[CASE])
    BOUNDS === nothing || !isdefined(BOUNDS, :KEPT) || println("  kept verdicts taken: ", join(["$(nameof(k)) $(v.passed ? "passed" : "refused"), $(length(v.entries)) entries, $(length(v.lookups)) lookups, $(length(v.code)) code, $(length(v.bindings)) bindings" for (k, v) in BOUNDS.KEPT], "; "))
end
