# points 1, 5: the notes a frame left at another's constants, where the frame is an entry too: one world, the entries in the order given.
using TraitWorld
const B = TraitWorld.Bounds
put(r, s::Symbol, v::String) = nothing
N = Ref(0)
function t(name, src, orders...)
    for o in orders
        k = N[] += 1
        M = Core.eval(Main, :(module $(Symbol(:Q, k)) end)); Core.eval(M, :(using TraitWorld)); Core.eval(M, :(@trait_module))
        include_string(M, "mutable struct Rec; n::Int; s::String; end\n" * src)
        ms = Method[only(methods(Base.invokelatest(getglobal, M, s))) for s in o]
        r = Base.invokelatest(B.check_bounds, M; ms, root = M)
        println(rpad(name, 18), join([string(v.method.name, " ", v.verdict) for v in r.verdicts], ", "))
    end
end
O = "o(r::Rec, s::Symbol) = (setproperty!(r, s, \"one\"); nothing)\n"
# e1 and e3 call h, h calls o at :n (raises at every run); o itself passes at its types (rule 18)
t("lost-fault", O * "h(r::Rec) = o(r, :n)\ne1(r::Rec) = h(r)\ne3(r::Rec) = h(r)", (:e1, :o, :e3), (:o, :e1, :e3), (:e1, :e3, :o))
# good calls o at :s (fine), bad at :n
t("other-constant", O * "good(r::Rec) = o(r, :s)\nbad(r::Rec) = o(r, :n)", (:good, :bad), (:bad, :good))
t("other-constant-h", "@noinline " * O * "good(r::Rec) = o(r, :s)\nbad(r::Rec) = o(r, :n)", (:o, :good, :bad), (:o, :bad, :good))
# the same for an entry at a sampled count beside one that is not
t("sampled-beside", "o(t::Tuple) = length((1, t...)) > 2 ? push!(Int[], \"x\") : Int[]\none(x::Int) = o((x,))\nany_(x::Int...) = o(x)", (:one, :any_), (:any_, :one))
