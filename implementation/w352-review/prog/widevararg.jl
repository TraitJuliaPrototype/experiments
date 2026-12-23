# w352-review (E-717): a wrong dispatch the fuzz found on `next` and the fix alike, reduced. An unspecialized vararg method's
# wide entry serves a call that a more specific method should take. With the library, and (`plain`) with no trait at all.
call(f, a...) = Base.invokelatest(f, a...)
if get(ARGS, 1, "") == "plain"
    abstract type G end; struct GG <: G end; const M = Real
    a1(x::Union{Vector{S}, G}) where {S} = 1; a1(@nospecialize(x...)) = 50
    a2(x::Union{G, Int}...) = 4; a2(@nospecialize(x...)) = 3
    a3(x::Union{G, Int}...) = 4; a3(@nospecialize(x::G)) = 2; a3(@nospecialize(x...)) = 3; a3(x::Vector{<:G}...) = 1
else
    using RP; const G = RP.Grow; const GG = RP.GW{Int}
    a1(x::Union{Vector{S}, G}) where {S} = 1; a1(@nospecialize(x...)) = 50
    a2(x::Union{G, Int}...) = 4; a2(@nospecialize(x...)) = 3
    a3(x::Union{G, Int}...) = 4; a3(@nospecialize(x::G)) = 2; a3(@nospecialize(x...)) = 3; a3(x::Vector{<:G}...) = 1
end
r(f, xs...) = join([string(call(f, x)) for x in xs], " ")
say(l, got, want) = println("widevararg: ", l, ": ", got, got == want ? "  as cold" : "  WRONG, cold gives $want")
say("a1 at UInt8, Type, String, then Vector{UInt8} twice", r(a1, 0x01, Int, "s", 0x02, 'c', [0x01], [0x01]), "50 50 50 50 50 1 1")
say("a2 at Type, String, Char, then Int twice", r(a2, Int, "s", 'c', 1.0, 1, 1), "3 3 3 3 4 4")
say("a3 at Int, Type, String, Tuple, Type, then Int twice", r(a3, 1, Int, "s", (1, sin), Float64, 1, 1), "4 3 3 3 3 4 4")
println("widevararg: which: ", [which(f, Tuple{T}).line for (f, T) in ((a1, Vector{UInt8}), (a2, Int), (a3, Int))])
# the live entries that serve a3 at Int, with their guards; then which part of a3 the case needs
function walk(g, x)
    if x isa Core.TypeMapEntry
        while x isa Core.TypeMapEntry; g(x); x = x.next; end
    elseif x isa Core.TypeMapLevel
        for k in fieldnames(Core.TypeMapLevel); isdefined(x, k) && walk(g, getfield(x, k)); end
    elseif x isa GenericMemory
        for i in 1:length(x); isassigned(x, i) && walk(g, x[i]); end
    end
end
show3(f) = walk(e -> (e.func isa Core.MethodInstance && Tuple{typeof(f), Int} <: e.sig && e.func.def.name === nameof(f) && e.max_world >= e.min_world) &&
                println("widevararg: entry ", e.sig, " for ", e.func.def.sig, " guards ", e.guardsigs), Core.methodtable.cache.cache)
show3(a3)
b1(x::Union{G, Int}...) = 4; b1(@nospecialize(x::G)) = 2; b1(@nospecialize(x...)) = 3
b2(x::Union{G, Int}) = 4; b2(@nospecialize(x::G)) = 2; b2(@nospecialize(x)) = 3
b3(x::Union{G, Int}...) = 4; b3(@nospecialize(x...)) = 3; b3(x::Vector{<:G}...) = 1
say("b1 (no Vector method)", r(b1, 1, Int, "s", (1, sin), Float64, 1), "4 3 3 3 3 4"); show3(b1)
say("b2 (no varargs)", r(b2, 1, Int, "s", (1, sin), Float64, 1), "4 3 3 3 3 4"); show3(b2)
say("b3 (no method at the set alone)", r(b3, 1, Int, "s", (1, sin), Float64, 1), "4 3 3 3 3 4"); show3(b3)
