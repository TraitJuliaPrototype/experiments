# random.jl: random edits, each side of the comparison (sides.jl, `random.sh`). An edit gives the calls of one inferred code instance a method of their own, more
# specific than the one they reached, that calls that one and hides its result's type: what the program does stays, what a check can prove of it
# does not.
#     random.jl list <file>             the edits that the target program's code offers, written to the file, one a line
#     random.jl within <seed> <n> <file> n of the file's edits in one session, each between two checks and taken back after
#     random.jl these 0 0 <file>        all of the file's edits, in their order, as `within`
#     random.jl across <seed> <file>    one of the file's edits before the session's first check, which loads the image
# One line per edit: the verdict. TARGET=second: the smaller program.
using Random
const FIRST = true
include(joinpath(@__DIR__, "session.jl")); include(joinpath(@__DIR__, "sides.jl"))
const M = get(ENV, "TARGET", "main") == "main" ? M1 : M2
function edit(mi)
    mi isa Core.MethodInstance && mi.def isa Method || return nothing
    isdefined(mi.def, :generator) && return nothing
    s = mi.specTypes
    (s isa DataType && isdispatchtuple(s) && !Base.isvatuple(s) && s != mi.def.sig && s <: mi.def.sig && length(s.parameters) > 1) || return nothing
    f = s.parameters[1]
    (f <: Core.Builtin || f <: Core.OpaqueClosure || f === typeof(Core.kwcall) || mi.def.module in (Core, CC)) && return nothing
    startswith(string(mi.def.name), "#") && return nothing
    x = [Symbol(:x, i) for i in 1:length(s.parameters)-1]
    args = [:($(x[i])::$(s.parameters[i+1])) for i in eachindex(x)]
    return :((f::$f)($(args...)) = Base.inferencebarrier(invoke(f, $(Tuple{Base.tail((Base.unwrap_unionall(mi.def.sig).parameters...,))...}), $(x...))))
end
plain_sig(mi) = Base.unwrap_unionall(mi.def.sig) === mi.def.sig         # (a signature `invoke` can be given as it is)
function offers()
    out = Core.MethodInstance[]; kept = TW._BUILD_BASE
    Base.visit(Core.methodtable) do m
        m isa Method || return
        for mi in Base.specializations(m)
            ci = isdefined(mi, :cache) ? mi.cache : nothing
            while ci !== nothing
                if (ci.owner === kept || ci.owner isa CC.ClosedCheck) && ci.max_world == typemax(UInt) && plain_sig(mi) && edit(mi) !== nothing
                    push!(out, mi); break
                end
                ci = isdefined(ci, :next) ? ci.next : nothing
            end
        end
    end
    return sort!(out; by = mi -> string(mi.specTypes))
end
methods_of(mi) = [m.method for m in Base._methods_by_ftype(mi.specTypes, -1, Base.get_world_counter())]
# (the edited methods run in the checks as in the session: the checks' own code keeps its world)
asked(id) = (before_question(); (r, t) = ask(M); answer(id, r, t); println(isfullytyped(r) ? "accepted" : "refused", " ", lpad(t, 5), " ms  ", id); flush(stdout))
const w0 = Base.get_world_counter()
mode = ARGS[1]
if mode != "debug"
if mode == "list"
    ask(M)
    open(ARGS[2], "w") do io; for mi in offers(); println(io, mi.specTypes); end; end
    exit()                                                 # (its end writes the image)
elseif mode == "within" || mode == "these"
    rng = Xoshiro(parse(Int, ARGS[2])); all = readlines(ARGS[4]); before_question(); ask(M)
    for i in (mode == "these" ? eachindex(all) : 1:parse(Int, ARGS[3]))
        line = mode == "these" ? all[i] : rand(rng, all); id = string(i, " ", line)
        try
            T = Core.eval(Main, Meta.parse(line)); m = Base._which(T); mi = CC.specialize_method(m.method, m.spec_types, m.sparams)
            old = Set(methods_of(mi)); Core.eval(Main, edit(mi))
            Base.invoke_in_world(w0, asked, id)
            new = only(m for m in Base.invokelatest(methods_of, mi) if !(m in old)); Base.delete_method(new)
        catch e; not_asked(id, e); println("not asked: ", id); end
    end
    asked("no edit, at the end")
elseif mode == "nothing"                                  # (each of the file's edits checked from nothing: the base's verdicts beside the stage's)
    NEVER || error("SIDE=never")
    for line in readlines(ARGS[2])
        r = try
            mi = (m = Base._which(Core.eval(Main, Meta.parse(line))); CC.specialize_method(m.method, m.spec_types, m.sparams))
            old = Set(methods_of(mi)); Core.eval(Main, edit(mi)); TW._drop_kept_checks!()
            r = Base.invokelatest(ask, M)[1]; new = only(m for m in Base.invokelatest(methods_of, mi) if !(m in old)); Base.delete_method(new)
            string(isfullytyped(r) ? "accepted" : "refused", " refusals ", length(r.refusals), " by name ", length(r.by_name), " raising ", length(r.raising))
        catch e; string("not asked: ", first(replace(sprint(showerror, e), '\n' => ' '), 120)); end
        println(line, "\t", r); flush(stdout)
    end
else
    all = readlines(ARGS[3]); rng = Xoshiro(parse(Int, ARGS[2]))
    for i in 1:50                                          # (the first of a random order that this session can read)
        s = rand(rng, all)
        T = try Core.eval(Main, Meta.parse(s)) catch; continue end
        m = try Base._which(T; raise = false) catch; nothing end
        m === nothing && continue
        mi = CC.specialize_method(m.method, m.spec_types, m.sparams); x = plain_sig(mi) ? edit(mi) : nothing
        x === nothing && continue
        Core.eval(Main, x); Base.invoke_in_world(w0, asked, s); println("loaded ", TW._LIST_LOADED[] !== nothing); break
    end
end
flush(stdout); ccall(:_exit, Cvoid, (Cint,), 0)
end
