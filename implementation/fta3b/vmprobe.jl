# FT-A3 (b): what the build's own check holds for verify_main's cases (its code instances; each record's rows that the
# program's members settle), to decide verify_main's targets and entry points on the check (a probe, no registry row of
# its own: part of E-601)
using TraitWorld
const CC = Base.Compiler
@trait Shape2 begin
    area2(s::Shape2)::Float64
end
struct Circ; r::Float64; end
struct Sq; a::Float64; end
area2(c::Circ) = 3.0 * c.r^2
area2(s::Sq) = s.a^2
@implement Shape2 Circ
@implement Shape2 Sq
total2(xs::Vector{Shape2}) = (s = 0.0; for x in xs; s += area2(x); end; s)
applyf(f::Callable{Tuple{Float64}, Float64}, x::Float64) = f(x)
double(x::Float64) = 2x
main1(n::Int) = total2(Shape2[Circ(1.0), Sq(Float64(n))]) + applyf(double, Float64(n))
scaled2(s::Shape2, k::Float64) = k * area2(s)
wrapsum(xs::Vector{Shape2}) = (s = 0.0; for x in xs; s += scaled2(compiled_for(x), 2.0)::Float64; end; s)
for (f, T) in ((main1, (Int,)), (wrapsum, (Vector{Shape2},)))
    world = Base.get_world_counter()
    sig = Base.signature_type(f, T)
    mi = CC.specialize_method(only(Base._methods_by_ftype(sig, 1, world)))
    keep = CC.ClosedCheck(TraitWorld._build_base())
    errs, parents = TraitWorld._with_build_settings(() -> CC.closed_check(Any[mi], world, TraitWorld._build_base(); keep))
    println("\n== ", sig, ": ", length(keep.codes), " code instances, ", count(e -> !e[1], errs), " errors")
    for ci in keep.codes
        m = CC.get_ci_mi(ci)
        (m.def isa Method && (m.def.module === Main || m.def.module === TraitWorld)) || continue
        r = CC.call_record(ci)
        println("  ", m.specTypes, r === nothing ? " (no record)" : "")
        r === nothing && continue
        for row in r.rows
            (row.flags & CC.CRF_NESTED) == 0 || continue
            ts = String[]
            for t in row.targets
                t isa Core.CodeInstance && (t = CC.get_ci_mi(t))
                (t isa CC.CallRecord || t isa CC.FrameBits) && (t = t.mi)
                push!(ts, t isa Core.MethodInstance ? string(t.specTypes) : t isa Core.MethodMatch ? "match " * string(t.spec_types) : string(typeof(t)))
            end
            println("     pc ", row.pc, " kind ", row.kind, " flags ", row.flags, " callee ", row.callee, " -> ", join(ts, "; "))
        end
    end
end
