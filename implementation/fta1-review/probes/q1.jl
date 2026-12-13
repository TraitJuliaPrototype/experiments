# FT-A1 review, probe Q1 (questions 1 and 4): code in an image compiled at an older set `RX`, validated in a session
# where a later package's method at a closed abstract type `AbsOld` meets `RX` only at an intersection no type is in yet,
# then a new type under `AbsOld` joins `RX` by an image (a pair with a new member: the switch does not walk it).
#   julia --project=<experiments/implementation> q1.jl o1|o2
# o1: QA, QH, QB, QM, QH2 (QH validated before QB's method exists)
# o2: QA, QB, QH, QM, QH2 (QH validated after QB's method exists: the validation's lookup drops g(::AbsOld) at the
#     unmet intersection, and QH's code holds no absence edge for the pair, since its own compilation never met it)
# QH2 is QH's twin, loaded after the new member: its edge to the same instance is validated with the instance's
# fast path, if set (`jl_promote_mi_to_current`, choice 6 of the stage's README).
push!(LOAD_PATH, joinpath(@__DIR__, "pkgs"))
using Traits
order = ARGS[1]
seq = order == "o1" ? [:QA, :QH, :QB, :QM, :QH2] : [:QA, :QB, :QH, :QM, :QH2]
latest(f, args...) = Base.invokelatest(f, args...)
function mi_at_set()
    QA = getglobal(Main, :QA)
    for m in latest(methods, QA.g)
        m.sig == Tuple{typeof(QA.g), QA.RX} || continue
        for mi in Base.specializations(m)
            mi.specTypes == Tuple{typeof(QA.g), QA.RX} && return mi
        end
    end
    return nothing
end
function status()
    s = String[]
    mi = isdefined(Main, :QA) ? mi_at_set() : nothing
    push!(s, "g(::RX)@RX instance fast path: " * (mi === nothing ? "no instance" : string(getfield(mi, :dispatch_status) & 0x2 != 0)))
    if isdefined(Main, :QA)
        QA = getglobal(Main, :QA)
        m = only([m for m in latest(methods, QA.g) if m.sig == Tuple{typeof(QA.g), QA.RX}])
        push!(s, "g(::RX) method fast path: " * string(m.dispatch_status & 0x2 != 0))
    end
    for (mod, f) in ((:QH, :h), (:QH2, :h2))
        isdefined(Main, mod) || continue
        M = getglobal(Main, mod); QA = getglobal(Main, :QA)
        mi = latest(Base.method_instance, getglobal(M, f), (QA.RX,))
        cis = String[]
        if mi !== nothing && isdefined(mi, :cache)
            ci = mi.cache
            while true
                push!(cis, string(Int(ci.min_world), ":", ci.max_world == typemax(UInt) ? "inf" : string(Int(ci.max_world)),
                                  ci.owner === nothing ? "" : " owner=other"))
                isdefined(ci, :next) || break; ci = ci.next
            end
        end
        push!(s, "$f@RX code " * (mi === nothing ? "(no instance)" : "[" * join(cis, ", ") * "]"))
    end
    return join(s, "; ")
end
for p in seq
    @eval using $p
    println("  after $p: ", status())
end
qa = getglobal(Main, :QA); qm = getglobal(Main, :QM)
m = latest(qm.M)
a = latest(qa.g, Base.inferencebarrier(m))
h = latest(getglobal(getglobal(Main, :QH), :h), Base.inferencebarrier(m))
h2 = latest(getglobal(getglobal(Main, :QH2), :h2), Base.inferencebarrier(m))
println("Q1 $order move1=", get(ENV, "JULIA_MEMBERSHIP_MOVE1", "default"), ": g(M()) = $a, h(M()) = $h, h2(M()) = $h2 (want abs, abs, abs): stale ",
        (a !== :abs) + (h !== :abs) + (h2 !== :abs))
