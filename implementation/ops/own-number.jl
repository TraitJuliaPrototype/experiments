# own-number.jl <A|B|C|D> : fully typed modules that own a concrete number: do the operations `@implement` writes for it pass their check? `user`: the owner's own line `zero(W)`.
using TraitWorld
number(f; more = :(nothing)) = Expr(:toplevel, :(module $(Symbol(:N, f))
    using TraitWorld
    @enforce_fully_typed @trait_module
    export $f, use
    struct $f; v::Float64; end
    $([:(Base.$g(a::$f, b::$f) = $f($g(a.v, b.v))) for g in (:+, :-, :*, :/)]...)
    $([:(Base.$g(a::$f, b::$f) = $g(a.v, b.v)) for g in (:(==), :isequal, :<, :<=, :isless)]...)
    Base.hash(a::$f, h::UInt) = hash(a.v, h)
    Base.zero(::Type{$f}) = $f(0.0); Base.zero(::$f) = $f(0.0); Base.one(::$f) = $f(1.0)
    $([:(Base.$g(a::$f) = $f($g(a.v))) for g in (:abs, :sqrt, :eps, :typemax)]...)
    Base.isnan(a::$f) = isnan(a.v); Base.oftype(::$f, x::Int) = $f(Float64(x)); Base.oftype(::$f, x::Float64) = $f(x)
    $more
end))
for (n, f, more) in (("the operations above alone", :A, :(nothing)),
                     ("the owner's own `zero(B)`", :B, :(use(x::Int)::B = zero(B))),
                     ("the membership", :C, :(@implement FloatLike C)),
                     ("the membership, the three at the type by the owner", :D, :(begin Base.one(::Type{D}) = D(1.0); Base.eps(::Type{D}) = D(eps(Float64)); Base.typemax(::Type{D}) = D(Inf); @implement FloatLike D end)))
    more isa Expr && more.head === :block && (more = Expr(:toplevel, more.args...))
    string(f) == ARGS[1] || continue
    r = try Core.eval(Main, number(f; more)); M = getglobal(Main, Symbol(:N, f)); c = Base.invokelatest(check_bounds, M); "passes, $(length(c.verdicts)) entries" catch e; first(sprint(showerror, e), 900) end
    println("=== ", n, ": ", r)
end
