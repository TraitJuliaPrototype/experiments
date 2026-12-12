# FT-S2 diagnosis: `==` at `Equatable`'s box in a package check, alone and beside other entries
using TraitWorld
for (name, extra) in (("Alone", ""), ("WithHash", "function digest(v::Vector{T})::UInt where {T}; h = UInt(0); for y in v; h = hash(y, h); end; return h; end"))
    code = """
    module Q$name
    using TraitWorld
    @warn_not_fully_typed @trait_module
    export countsame
    function countsame(v::Vector{T}, x::T)::Int where {T <: Base.Equatable}
        n = 0
        for y in v
            y == x && (n += 1)
        end
        return n
    end
    $extra
    end"""
    include_string(Main, code)
    M = getglobal(Main, Symbol("Q", name))
    r = Base.invokelatest(check_fully_typed, M; own = true)
    println("=== ", name, ": ", isfullytyped(r))
    isfullytyped(r) || show(stdout, MIME"text/plain"(), r); println()
end
ci = Base.code_typed(==, (Core.Dynamic{Base.Equatable}, Core.Dynamic{Base.Equatable}))
println(ci)
