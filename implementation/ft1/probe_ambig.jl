# What the method lookup answers at an ambiguous call: a plain one, and a member of two traits whose methods both take it
using TraitWorld
const CC = Base.Compiler
g(x::Integer, y) = 1
g(x, y::Integer) = 2
module P5A
using TraitWorld
@trait X5 begin; v5(x::X5)::Float64; end
g5(x::X5) = v5(x)
end
module P5B
using TraitWorld
import ..P5A
@trait Y5 begin; w5(y::Y5)::Float64; end
P5A.g5(y::Y5) = w5(y) * 2
end
struct M5; v::Float64; end
P5A.v5(m::M5) = m.v
P5B.w5(m::M5) = m.v
@implement P5A.X5 M5
@implement P5B.Y5 M5
w = Base.get_world_counter()
for tt in (Tuple{typeof(g), Int, Int}, Tuple{typeof(P5A.g5), M5})
    r = CC.findall(tt, CC.InternalMethodTable(w); limit = -1)
    println(tt, ": matches ", r === nothing ? nothing : length(r.matches), ", ambig ", r === nothing ? nothing : r.ambig,
            ", _methods_by_ftype ", length(Base._methods_by_ftype(tt, -1, w)), ", which ", try Base.which(tt) catch e; typeof(e) end)
end
# with the ambiguous methods included
for tt in (Tuple{typeof(g), Int, Int}, Tuple{typeof(P5A.g5), M5}, Tuple{typeof(+), Int, String})
    mn = Ref{UInt}(typemin(UInt)); mx = Ref{UInt}(typemax(UInt)); has = Ref{Int32}(0)
    ms = Base._methods_by_ftype(tt, nothing, -1, w, true, mn, mx, has)
    println(tt, ": with the ambiguous included ", ms === nothing ? nothing : length(ms), ", has ambiguity ", has[])
end
