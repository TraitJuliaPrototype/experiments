# ne8: a plain package's method of Julia's `length` whose body, at a constant, calls one method of `k`, and at the
# argument's type more than Julia's limit of them (Julia then infers none and keeps no edge to them).
module KB
export C
struct BT; x::Int; end
const C = BT(1)
const REF = Ref{Any}("s")
k(x::Int) = 5
k(x::String) = 1; k(x::Symbol) = 2; k(x::Char) = 3; k(x::Float64) = 4; k(x::Bool) = 6
Base.@constprop :aggressive Base.length(t::BT) = k(t.x == 1 ? 1 : REF[])
end
