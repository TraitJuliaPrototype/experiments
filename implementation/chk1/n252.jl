# One case of gate n252, in a process of its own: n252.jl <the later package or none>. BGive and BUse come from their images.
using TraitWorld, BGive, BUse
const B = TraitWorld.Bounds
right(ok, what) = println(ok ? "right " : "WRONG ", what)
inner(e) = e isa LoadError ? inner(e.error) : e
again(M) = (r = Base.invokelatest(check_bounds, M); (all(v -> v.verdict === :pass, r.verdicts), [String(v.method.name) for v in r.verdicts if v.verdict !== :pass]))
include_string(Main, "module D1\nusing TraitWorld, BUse\n@enforce_fully_typed @trait_module\nexport d\nfunction d(A::Vector{K}, p::Pair{K, Int})::Int where {K}\nreturn use(A, p)\nend\nend\n")
right(B.passed(BGive) && B.passed(BUse) && B.RECHECKED[] == 0, "a caller passes by the images' verdicts, none checked again")
right(Base.invokelatest(BUse.use, ["a", "b"], "a" => 1) === 2, "and runs")
c = Symbol(ARGS[1]); c === :none && exit()
@eval using $c
include_string(Main, "module D2\nusing TraitWorld, BUse\n@warn_not_fully_typed @trait_module\nexport d\nfunction d(A::Vector{K}, p::Pair{K, Int})::Int where {K}\nreturn use(A, p)\nend\nend\n")
L = getglobal(Main, c); at = try Base.invokelatest(BUse.use, [L.My(1)], L.My(1) => 1) catch e; e end
if c === :BLateFine      # a method that keeps the declaration
    right(B.passed(BGive) && again(BGive)[1], "a later method of the function handed on, within its declaration: BGive still passes"); right(at === 1, "and serves the later type")
elseif c === :BLateOwn   # a plain package's, outside the declaration: reported to its author (at its definition), an error where it runs
    right(B.passed(BGive), "a later plain method outside the declaration: BGive's verdict stands"); right(at isa Exception, "the call at its type raises, and gives no wrong value: $(typeof(at))")
else                     # a plain package's method of Base's function, which the reading at the open value takes
    right(!B.passed(BGive), "a later method of Base's `iterate` that breaks it: BGive's kept verdict does not stand"); a = again(BGive)
    right(!a[1] && a[2] == ["walk"], "checked again, the one that calls `iterate` itself is refused; in Julia's `any` the later package's method at its own type is that package's matter (finding 664): $(a[2])"); right(at isa Exception, "the call at its type raises: $(typeof(at))")
end
