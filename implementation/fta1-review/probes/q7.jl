# FT-A1 review, probe Q7 (question 4): the instance-level fast path set at an image's validation
# (`jl_promote_mi_to_current`) is set in the world as it is, not by could join, and a pair the switch leaves out does
# not clear it. A later image's edge to the instance is then accepted by verify_call's fast path.
#   julia --project=<experiments/implementation> q7.jl promote|nopromote
# promote: QA, QB0, QB2, QHc (sets the instance's fast path), QM0 (M joins RX, not walked), QH3 (validated after);
# nopromote: the same without QHc (the control: no instance fast path, the validation looks up).
push!(LOAD_PATH, joinpath(@__DIR__, "pkgs"))
using Traits
order = ARGS[1]
seq = order == "promote" ? [:QA, :QB0, :QB2, :QHc, :QM0, :QH3] : [:QA, :QB0, :QB2, :QM0, :QH3]
latest(f, args...) = Base.invokelatest(f, args...)
function mibit()
    qa = getglobal(Main, :QA)
    for m in latest(methods, qa.g)
        m.sig == Tuple{typeof(qa.g), qa.RX} || continue
        for mi in Base.specializations(m)
            mi.specTypes == Tuple{typeof(qa.g), qa.RX} && return string(getfield(mi, :dispatch_status) & 0x2 != 0)
        end
    end
    return "no instance"
end
function worlds(modname, f, T)
    isdefined(Main, modname) || return ""
    mi = latest(Base.method_instance, getglobal(getglobal(Main, modname), f), (T,))
    (mi === nothing || !isdefined(mi, :cache)) && return " $f: no code"
    ci = mi.cache
    return " $f code $(Int(ci.min_world)):" * (ci.max_world == typemax(UInt) ? "inf" : string(Int(ci.max_world)))
end
for p in seq
    @eval using $p
    qa = getglobal(Main, :QA)
    println("  after $p: g(::RX)@RX instance fast path ", mibit(), worlds(:QHc, :hc, qa.S0),
            isdefined(Main, :QM0) ? worlds(:QH3, :h3, getglobal(Main, :QM0).M) : "")
end
qa = getglobal(Main, :QA); qm = getglobal(Main, :QM0)
m = latest(qm.M)
a = latest(qa.g, Base.inferencebarrier(m)); b = latest(getglobal(getglobal(Main, :QH3), :h3), m)
println("Q7 $order move1=", get(ENV, "JULIA_MEMBERSHIP_MOVE1", "default"), ": g(M()) = $a, h3(M()) = $b (want abs, abs): stale ",
        (a !== :abs) + (b !== :abs))
