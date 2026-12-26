# The must-refuse corpus (the Fable review of 2026-12-11, §5): one small package per way a type can be told apart, each
# with what breaks it. A row passes where the package check refuses the package (or its later edit), or else the
# program's check passes: `fully_typed(main, (Vector{String},))` for a program, the declaration holding at run time for
# a method of a declared function. A row marked `pass` is a false refusal to avoid: the package defines and its check
# holds. One line per row.
# ne6: as ../ne5/corpus.jl, with the frames read past the edges and the predicate's undecided answers after each row.
# ne5: the tripwire's count after each row (the bounds engine's statements typed outside its rules), and the engine read
# from the library (compiled in: the engine of every module's end). ne4: run by corpus.sh, one process per row (a row's refusal never depends on the rows before it); at an edit the
# runner calls no check of its own: the edit is refused by the engine's own path (the definition hook), or not at all.
#     julia --startup-file=no --project=<TraitWorld tree> corpus.jl [-v] [row files or ids…]
using TraitWorld, Test
const DIR = get(ENV, "CORPUS_DIR", joinpath(@__DIR__, "rows"))
const VERBOSE = "-v" in ARGS
want = Set(filter(!=("-v"), ARGS))
rows = Any[]
for f in (any(endswith(".jl"), want) ? sort(collect(filter(endswith(".jl"), want))) : sort(readdir(DIR)))
    endswith(f, ".jl") || continue
    r = Base.include(Module(), isabspath(f) ? f : joinpath(DIR, f))
    (isempty(want) || any(endswith(".jl"), want) || r.id in want) && push!(rows, r)
end
ENGINE = isdefined(TraitWorld, :Bounds) && TraitWorld.Bounds.use_bounds() ? "bounds" : "present"
get(ENV, "CORPUS_QUIET", "") == "1" || println("must-refuse corpus: julia ", Base.GIT_VERSION_INFO.commit_short, ", TraitWorld ",
        readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`), ", ", length(rows), " rows, engine ", ENGINE)

# (the surface check's refusal at a module's end in `@enforce_fully_typed` is a refusal too, traits §13: FT-T1)
const CHECK_ERRORS = (TraitWorld.PackageCheckError, TraitWorld.DeclarationError, TraitWorld.ImplementError, TraitWorld.SurfaceError)
const BOUNDS = "PackageCheckError: the check of"            # (as the engine writes it)
inner(e) = (while e isa LoadError; e = e.error; end; e)
firstline(e) = replace(first(split(sprint(showerror, e), '\n'), 1)[1], r"\s+" => " ")
CHECKED(src) = [m.captures[1] for m in eachmatch(r"module (\w+)\n(.*?)\nend\n"s, src) if occursin("@enforce_fully_typed", m.captures[2])]
const NOTYET = Ref(0)
function refusal(code)
    try
        include_string(Main, code)
        return nothing
    catch e
        e = inner(e)
        any(T -> e isa T, CHECK_ERRORS) && return sprint(showerror, e)
        return "ERROR " * firstline(e)
    end
end
# the program's check: (true/false, what it found)
function program_check(r)
    kind, what = r.check
    if kind === :fully_typed
        P = Base.invokelatest(getglobal, Main, what)::Module
        rep = Base.invokelatest(fully_typed, Base.invokelatest(getglobal, P, :main), (Vector{String},))
        ok = Base.invokelatest(isfullytyped, rep)
        ok && return true, "fully typed"
        nm = rep.nomethods
        return false, isempty(nm) ? "not fully typed" : string("no method ", nm[1].call, " (", basename(string(nm[1].file)), ":", nm[1].line, ")")
    elseif kind === :verdict
        # rule 10's verdict in a module that nothing refuses (a plain one): reported, not within
        M = Base.invokelatest(getglobal, Main, what)::Module
        rep = Base.invokelatest(check_declared, M)
        isempty(rep.faults) && return false, string("check_declared(", what, "): every method within")
        return true, string("check_declared(", what, "): ", rep.faults[1].kind)
    else
        v = try Base.invokelatest(include_string, Main, what) catch e; e end
        v === true && return true, "the declaration holds"
        return false, v isa Exception ? string("raises ", firstline(v)) : string(what, " is ", v)
    end
end
npass = 0
ndev = 0
for r in rows
    reason = ENGINE == "bounds" ? nothing : get(r, :reason, nothing)        # (the present check's words)
    ref = refusal(r.package)
    stage = "package"
    reported = false
    if ref === nothing && haskey(r, :after)
        logs = Test.collect_test_logs() do
            ref = refusal(r.after)
        end[1]
        stage = "edit"
        # a row marked `report`: the edit is reported to the module that answers for it (a plain pirate, traits §12.2)
        reported = haskey(r, :report) && any(l -> occursin(r.report, string(l.message)), logs)
    end
    refused = ref !== nothing && !startswith(ref, "ERROR") && (reason === nothing || occursin(reason, ref))
    ref !== nothing && startswith(ref, "ERROR") && (refused = false)
    prog = (false, "")
    if ref === nothing
        haskey(r, :program) && include_string(Main, r.program)
        prog = try program_check(r) catch e; (false, "check failed: " * firstline(inner(e))) end
    end
    ok = r.expect === :refuse ? (refused || prog[1]) : r.expect === :report ? (refused || reported || prog[1]) :
         (ref === nothing && prog[1])
    dev = get(r, :deviation, nothing)
    global npass += ok
    !ok && dev !== nothing && (global ndev += 1)
    # which check refused, and for the bounds check whether a fault of its own reason is among the faults, or only "not
    # yet" (the review of the new engine, A3: both counts apart)
    flines = ref === nothing ? String[] : String[l for l in split(ref, '\n') if startswith(l, "  ") && occursin(r"^  \S+: \w+: ", l)]
    # (a fault of its own reason: any kind but "not yet", and not rule 10 at a result the engine typed `Any`, which follows
    # from a "not yet")
    ownf(l) = !occursin(r"^  \S+: notyet: ", l) && !occursin(r"^  \S+: result: returns Any,", l)
    notyet = ref !== nothing && startswith(ref, BOUNDS) && !isempty(flines) && all(l -> occursin(r"^  \S+: notyet: ", l), flines)
    notyet && (NOTYET[] += 1)
    by = ref === nothing ? "-" : startswith(ref, "ERROR") ? "error" : first(split(ref, ':'))
    of_engine = ref !== nothing && startswith(ref, BOUNDS)
    of_engine && (by = notyet ? "bounds, not yet only" : any(ownf, flines) ? "bounds, own reason" : "bounds, rule 10 at a not-yet result")
    of_engine && (by *= string("; ", join(sort(unique([match(r"^  \S+: (\w+): ", l).captures[1] for l in flines])), ",")))
    what = refused ? string("refused at its ", stage, ": ", first(replace(ref, r"\s+" => " "), 160)) :
           ref !== nothing ? string("refused at its ", stage, (reason === nothing ? "" : string(", not for \"", reason, "\"")), ": ", first(replace(ref, r"\s+" => " "), 160)) :
           string("defines; program: ", prog[2])
    reported && (what = string("reported at its edit to the module that answers for it; ", what))
    println(rpad(r.id, 5), " ", rpad(r.way, 74), " must ", rpad(string(r.expect), 6), " ",
            ok ? "PASS" : dev === nothing ? "FAIL" : "XFAIL (" * dev * ")", "  [", by, "]  ", what)
    # the tripwire (the bounds engine): its hits in this row's process, each statement typed outside the engine's rules
    if ENGINE == "bounds"
        fr, ns, nh = TraitWorld.Bounds.tripwire()
        println("  tripwire: ", fr, " frames, ", ns, " statements at a stand-in, ", nh, " hits")
        for h in TraitWorld.Bounds.TRIP
            println("  tripwire hit: ", h[1] isa Method ? string(h[1].module, ".", h[1].name) : h[1], " statement ", h[2], " ", h[3], " (mark ", h[4], "): ", h[5])
        end
        TraitWorld.Bounds.tripwire_reset!()
        # (ne6: the frames the pass inferred whose faults no edge reaches, read by the verdict; the entry's predicate's
        # undecided answers, read as "holds")
        println("  past the edges: ", TraitWorld.Bounds.UNREACHED[], " frames with faults; undecided: ", TraitWorld.Bounds.UNDECIDED_N[], " answers")
        TraitWorld.Bounds.UNREACHED[] = 0; TraitWorld.Bounds.UNDECIDED_N[] = 0
    end
    # the report's faults, for reading why
    if ref !== nothing && VERBOSE
        n = 0
        for l in split(ref, '\n')[2:end]
            occursin(r"^\s*$", l) && continue
            occursin(r"fully typed|refusal|fault|rule|no method|raises|returns|wider|dispatch", l) || continue
            println("        ", first(strip(l), 230)); n += 1
            n >= 8 && break
        end
    end
end
get(ENV, "CORPUS_QUIET", "") == "1" && exit(0)
println("not yet: ", NOTYET[], " rows refused with a construct the engine does not handle yet among their faults (a refusal; for a row that must pass, not decided)")
println("rows: ", npass, " of ", length(rows), " pass", ndev > 0 ? string("; ", ndev, " expected failure", ndev == 1 ? "" : "s", " of a deviation row") : "")
