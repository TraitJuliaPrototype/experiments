# E-922: what the passed entries of the two cores ask of Julia's own code, each call checked as a build of its own
# E-923: every fault of the entries that do not pass, for the classification (classify.py)
include("onepass.jl")
module App; end
import TraitTables, TraitDifferentialEquations
const ODECore = TraitDifferentialEquations.ODECore
isjulia(m) = (r = Base.moduleroot(m); r === Base || r === Core || Base.PkgId(r).uuid !== nothing && Base.is_stdlib(Base.PkgId(r)))
holds(t) = t isa Type && TW.Bounds.eval(:(x -> occursin("Opaque{", string(x))))(t)
function entry_instance(v)
    sub(T, d = 0) = d > 12 ? T : T isa DataType && T.name === (TW.Opaque.body::DataType).name ? Float64 :
        T isa DataType && T.name.name === :Dynamic && occursin("Column", string(T)) ? Vector{Float64} :
        T isa DataType && !isempty(T.parameters) ? T.name.wrapper{Any[sub(p, d + 1) for p in T.parameters]...} : T
    sub(v.sig)
end
function check1(sig, world)
    ms = Base._methods_by_ftype(sig, 1, world); (ms isa Vector && length(ms) == 1) || return nothing
    o = CC.ClosedCheck(BASE); mi = CC.specialize_method(ms[1])
    es, _ = with_check(() -> nothing, o, world) === nothing ? TW._with_build_settings(() -> CC.closed_check(Any[mi], world, BASE)) : error()
    [e.second for e in es if !e.first && !(e.second isa CC.TrimVerifier.DeclaredWider) && !(e.second isa CC.TrimVerifier.NoMethod)]
end
where_of(e) = e isa CC.TrimVerifier.CallMissing ? string(sh(CC.get_ci_mi(e.codeinst).def, 90), " :: ", sh(sprint(io -> CC.TrimVerifier.verify_print_stmt(io, e.codeinfo, e.sptypes, e.stmtidx)), 130)) : sh(sprint(showerror, e), 200)
for (label, M) in (("TableCore", TraitTables.TableCore), ("ODECore", ODECore))
    r = check_bounds(M); world = Base.get_world_counter()
    println("### ", label, " entries ", length(r.verdicts), " pass ", count(v -> v.verdict === :pass, r.verdicts))
    ob = Dict{Any,Vector{Any}}()
    for v in r.verdicts, o in v.obligations
        v.verdict === :pass && push!(get!(ob, o.sig, Any[]), v.method.name)
    end
    all_ob = Set(o.sig for v in r.verdicts for o in v.obligations)
    n = Dict(:julia_ok => 0, :julia_bad => 0, :other => 0, :nomatch => 0); bad = Dict{String,Vector{Any}}(); badsig = Set{Any}()
    for (sig, who) in ob
        ms = Base._methods_by_ftype(sig, 1, world)
        (ms isa Vector && length(ms) == 1) || (n[:nomatch] += 1; continue)
        isjulia(ms[1].method.module) || (n[:other] += 1; continue)
        es = try check1(sig, world) catch err; [err] end
        if isempty(es) n[:julia_ok] += 1 else
            n[:julia_bad] += 1; push!(badsig, sig); println("OBL ", sh(sig, 150), " errors ", length(es), " asked by ", join(unique(who), ","))
            for e in es; push!(get!(bad, where_of(e), Any[]), sig); end
        end
    end
    println("distinct obligations of passed entries ", length(ob), " (of all entries ", length(all_ob), "): ", n)
    println("control: map(abs, ::Vector{Any}) errors ", length(check1(Tuple{typeof(map),typeof(abs),Vector{Any}}, world)))
    m = [0, 0, 0]
    for sig in all_ob
        haskey(ob, sig) && continue
        ms = Base._methods_by_ftype(sig, 1, world)
        (ms isa Vector && length(ms) == 1 && isjulia(ms[1].method.module) && !occursin("Opaque{", string(sig)) && Base.isdispatchtuple(sig)) || (m[3] += 1; continue)
        es = try check1(sig, world) catch err; [err] end
        isempty(es) ? (m[1] += 1) : (m[2] += 1; println("OTHER ", sh(sig, 150), " errors ", length(es), " ", where_of(es[1])))
    end
    println("the obligations of the other entries on Julia's code: build ", m[1], ", do not ", m[2], ", not asked (another owner's, or no concrete signature) ", m[3])
    hit = [v for v in r.verdicts if v.verdict === :pass && any(o -> o.sig in badsig, v.obligations)]
    println("passed entries that rest on one that does not build: ", length(hit), ": ", join([v.method.name for v in hit], " "))
    for (w, s) in sort!(collect(bad); by = x -> -length(x[2])); println("  AT ", length(s), "x ", w); end
    println("-- the passed entries themselves, their variables at Float64, a column at Vector{Float64}")
    k = [0, 0, 0]
    for v in r.verdicts
        v.verdict === :pass || continue
        sig = try entry_instance(v) catch; nothing end
        (sig === nothing || !Base.isdispatchtuple(sig) || occursin("Dynamic{", string(sig))) && (k[3] += 1; continue)
        es = try check1(sig, world) catch err; [err] end
        es === nothing ? (k[3] += 1) : isempty(es) ? (k[1] += 1) : (k[2] += 1; println("ENTRY ", sh(sig, 120), " errors ", length(es)); foreach(e -> println("    ", where_of(e)), first(es, 4)))
    end
    println("passed entries built on their own: 0 errors ", k[1], ", errors ", k[2], ", not asked (a box or an open type) ", k[3])
    for v in r.verdicts
        v.verdict === :pass && continue
        println("NP\t", label, "\t", v.verdict, "\t", sh(string(v.method.name, v.sig === nothing ? "" : string("(", join(string.(Base.unwrap_unionall(v.sig).parameters[2:end]), ", "), ")")), 160), "\t", v.method.line)
        for f in unique(f -> (f.kind, string(f.what), f.line), v.faults); println("F\t", f.kind, "\t", basename(string(f.file)), ":", f.line, "\t", first(string(f.what), 330)); end
    end
end
