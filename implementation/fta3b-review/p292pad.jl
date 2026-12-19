# debug: does the check's result for the ODE program with callbacks depend on the process's allocation history? The
# check is run after `PAD` mutable objects are allocated and kept (nothing else differs); the verifier's faults counted.
# With REC=none the check writes no record.
#     ENV VERIFY=0 ODE_PLAIN=0 PAD=<n> julia --project=<env-demo> n74pad.jl <the app>
using TraitWorld
const CC = Base.Compiler
include(ARGS[1])
const PAD = [Ref(i) for i in 1:parse(Int, get(ENV, "PAD", "0"))]
world = Base.get_world_counter()
sig = Tuple{typeof(Main.main), Vector{String}}
mi = CC.specialize_method(Base._methods_by_ftype(sig, 1, world)[1])
base = TraitWorld._build_base()
world = Base.get_world_counter()
keep = CC.ClosedCheck(base; package = false)
# REC=none: the check writes no record (its mode's `record`), to see whether writing the record changes what it infers
get(ENV, "REC", "") == "none" && (keep.mode = CC.CompileMode(keep.mode; record = :none))
got = TraitWorld._with_build_settings(() -> CC.closed_check(Any[mi], world, base; keep))
errors = got[1]
println("PAD ", length(PAD), " record ", keep.mode.record, " rounds ", got[4], " errors ", length(errors), ": ",
        join(sort([string(CC.get_ci_mi(e.site.codeinst)) for (w, e) in errors if e isa CC.TrimVerifier.NoMethod]), "; "))
