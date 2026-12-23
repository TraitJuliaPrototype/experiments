# ne8: what the engine's pass types a call at constants as, against Julia: does it propagate a constant into another
# owner's method, and does the result rest on more than Julia's code at the call's types? (`logs/constdbg-<label>.log`)
using TraitWorld, KB
const B = TraitWorld.Bounds
Core.eval(KB, quote
    Base.@constprop :aggressive Base.size(t::BT) = t.x == 1 ? 1 : "s"
    Base.@constprop :aggressive Base.axes(t::BT) = k(t.x == 1 ? 1 : REF[])::Int
    Base.@constprop :aggressive Base.ndims(t::BT, i::Int) = i == 1 ? 1 : "s"
    Base.@constprop :aggressive Base.eachindex(t::BT) = i(t.x)
    Base.@constprop :aggressive i(x) = x == 1 ? 1 : "s"
end)
Core.eval(Main, :(module Q; using KB
    a()::Int = length(C); b()::Int = size(C); c()::Int = axes(C); d()::Int = ndims(C, 1); e()::Int = eachindex(C); f()::Int = length(KB.C)
    end))
const AT = (a = (length, (KB.BT,)), b = (size, (KB.BT,)), c = (axes, (KB.BT,)), d = (ndims, (KB.BT, Int)), e = (eachindex, (KB.BT,)), f = (length, (KB.BT,)))
for n in keys(AT)
    r = B.check_bounds(Q; ms = [only(methods(getglobal(Q, n)))])
    println(n, ": Julia at the types ", only(Base.return_types(AT[n]...)), ", at the constant ", only(Base.return_types(n === :d ? (() -> ndims(KB.C, 1)) : @eval(() -> $(AT[n][1])(KB.C)), ())),
            "; the engine ", [(v.verdict, [string(x.kind, " ", x.what) for x in v.faults]) for v in r.verdicts])
end
