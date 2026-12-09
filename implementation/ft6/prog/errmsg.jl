# `repr` and `string` of a value in an error's message (the plan's §5.1; E-566's pattern (a))
function check(n::Int, s::String, sym::Symbol, x::Float64)
    n > 0 || throw(ArgumentError("n = $(repr(n)), s = $(repr(s)), sym = $(repr(sym)), x = $x: n must be positive"))
    n < 100 || throw(DomainError(n, string("too large for ", sym, " at ", x)))
    return n
end
function @main(args::Vector{String})::Cint
    n = length(args) - 1
    r = try
        check(n, "abc", :col, 1.5)
    catch e
        e isa ArgumentError ? (println(e.msg); -1) : rethrow()
    end
    println(r)
    return 0
end
