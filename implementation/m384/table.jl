# The probe table: Pm384's lists as loaded, their lookups, then many later insertions of both kinds.
#     julia --project=env table.jl
include("layout.jl"); using .Layout
using Pm384
const P = Pm384
const FS = (:hashed, :one, :mixed, :nohash, :onenohash, :none, :single, :many)
meth(f) = only(methods(getfield(P, f)))
insts(m) = (s = m.specializations; s isa Core.MethodInstance ? Any[s] : Any[x for x in s if x !== nothing])
picture(m) = (s = m.specializations; s isa Core.MethodInstance ? "single" :
    s === Core.svec() ? "Julia's empty list" : string(join(x === nothing ? '.' : Layout.hashof(x) == 0 ? 'n' : 'H' for x in s), "  index ", sort!(Int[Int(k) for k in m.speckeyset if k != 0])))
say(xs) = isempty(xs) ? "right" : join(xs, "; ")
bad = 0
for f in FS
    m = meth(f); had = insts(m)
    global bad
    a = Layout.faults(m); bad += !isempty(a)
    println(rpad(f, 10), " loaded     ", rpad(picture(m), 60), " ", say(a))
    want = Any[mi.specTypes for mi in had]
    order = f in (:mixed, :none, :nohash) ? (1, 0) : (0, 1)      # which kind comes first
    for i in 1:40, k in order
        T = Val{i}
        mi = P.inst(getfield(P, f), k == 0 ? Union{T,Symbol} : T)
        push!(want, mi.specTypes)
    end
    now = insts(m)
    lost = count(x -> !any(y -> y === x, now), had)
    b = Layout.faults(m)
    length(now) == length(want) || push!(b, string(length(now), " instances where ", length(want), " were made"))
    lost == 0 || push!(b, string(lost, " of the loaded instances lost"))
    bad += !isempty(b)
    println(rpad("", 10), " +80        ", rpad(string(length(now), " instances"), 60), " ", say(b))
end
println(bad == 0 ? "TABLE: OK" : "TABLE: $bad faulty lists")
