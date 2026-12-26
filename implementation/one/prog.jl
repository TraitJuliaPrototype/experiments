# E-1015, point 2: the calls of a program's build (the closed check of its `main`, from the record of each inferred call), and what each binds
# the variables of a checked package's method to.      julia prog.jl <file.jl> [stop]
#   A file in the form of the demonstration session (`#-- <step>` lines) is run in Main up to the step whose name starts with `stop`.
using TraitWorld
const TW = TraitWorld; const CC = Base.Compiler
include("bindings.jl")
const FILE, STOP = ARGS[1], get(ARGS, 2, "")
let s = read(FILE, String), ps = split(s, r"^#-- "m)
    if STOP == ""
        Base.include(Main, FILE)
    else
        for p in ps[2:end]
            name, body = split(p, '\n'; limit = 2)
            startswith(name, STOP) && break
            redirect_stdout(() -> include_string(Main, body, "session, step $name"), devnull)
        end
    end
end
const NAMES = Symbol.(split(get(ENV, "MAINS", "main"), ','))
function run_(f, types, name)
    sig = Base.signature_type(f, types)
    r = TW.fully_typed_by_type(sig); world = Base.get_world_counter()
    keep = TW._LAST_ANSWER[]::CC.ClosedCheck
    mi0 = CC.specialize_method(only(Base._methods_by_ftype(sig, 1, world)))
    codes = TW._reached_codes(keep, mi0, world)
    rows = Any[]; ent = Any[]; norec = Set{Any}(); insts = Set{Any}(); byrow = Set{Any}()
    for ci in codes
        mi = CC.get_ci_mi(ci); mi.def isa Method || continue
        Bindings.whose(mi.def) in (:julia, :library) || push!(insts, mi)
        rec = CC.call_record(ci)
        rec === nothing && (push!(norec, mi); continue)
        for row in rec.rows, t in row.targets
            tm = TW._target_instance(t)
            (tm isa Core.MethodInstance && tm.def isa Method) || continue
            push!(byrow, tm)
            f, l = TW._row_place(rec, row)
            Bindings.rows!(rows, mi, string(basename(string(f)), ":", l), tm.def, tm.sparam_vals, tm.specTypes)
            Bindings.enters!(ent, mi, string(basename(string(f)), ":", l), tm.def, tm.specTypes)
        end
    end
    println("PROGRAM\t$name\trefusals $(length(r.refusals))\tno method $(length(r.nomethods))\tcodes $(length(codes))\twithout a record $(length(norec))\tinstances of packages' methods $(length(insts)), not a target of any row $(length(setdiff(insts, byrow)))")
    Bindings.print_counts(name, rows); Bindings.print_rows("BUILD\t$name", rows); Bindings.print_rows("ENTER\t$name", ent; all = true)
    # (an instance at such a binding that no row names)
    for mi in setdiff(insts, byrow)
        q = Any[]; Bindings.rows!(q, mi, "?", mi.def, mi.sparam_vals, mi.specTypes); Bindings.print_rows("ALONE\t$name", q)
    end
end
for n in NAMES
    f = getglobal(Main, n)
    Base.invokelatest(run_, f, n === :main ? (Vector{String},) : Tuple(Base.unwrap_unionall(only(methods(f)).sig).parameters[2:end]), string(first(splitext(basename(FILE))), n === :main ? "" : "/$n"))
end
exit(0)      # (else Julia runs the file's `@main` now)
