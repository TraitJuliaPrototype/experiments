# cases.jl: kept results under edits (the gates n283 to n287). `including` it defines the program and the edits; as a program,
#     julia --project=<TraitWorld tree> cases.jl across|within <edit>
# asks for the program's verdict, with what earlier checks left, after the edit, and then with nothing kept, and prints one line each.
# - across: the edit comes before the session's first check, which loads the image that an earlier session's checks left (`write`);
# - within: the edit comes between two checks of one session.
# BREAK=<name>: a rule taken out of the running compiler (`breaks`), under which a gate must fail.
using TraitWorld, Keeps
const TW = TraitWorld
const CC = Core.Compiler
struct Red; n::Int; end
Keeps.hue(r::Red)::Int = r.n
@implement Keeps.Colour Red
# a pattern's members are those the program makes: one that makes a `Tint{String}` is refused, and that member's own code makes another
struct Tint{T}; n::T; end
Keeps.hue(t::Tint{T}) where {T} = (T === Int ? t.n : isempty(t.n) ? Keeps.paint(Colour[Tint(t.n)]) : length(string(Base.inferencebarrier(1) + 1)))::Int
@implement Keeps.Colour Tint{T} where {T}
function main(args::Vector{String})
    v = Float64[length(a) for a in args]
    println(Keeps.label(length(v)), Keeps.total(v), Keeps.show_one(1.0))
    println(Keeps.tell(Keeps.Plain(1)), Keeps.nearest(v))
    println(Keeps.paint(made(length(args))), Keeps.steps(length(v)), Keeps.watch(Keeps.Handle(1)), Keeps.watched(1, Keeps.Handle(1)))
    return 0
end
made(n::Int) = Colour[Tint(n), Red(2)]
function other(args::Vector{String})
    println(Keeps.paint(Colour[Tint("b"), Red(2)]))
    return 0
end
# a function handed on from a field that says only `Function`: a member that a later round finds. The method that boxes it is inlined in its caller, and
# its own callee is inferred at a constant: nothing but its edges names the code that the round before inferred
const Floats = Callable{Tuple{Float64}, Float64}; const Ints = Callable{Tuple{Int}, Int}
at_floats(f::Floats, x::Float64) = compiled_for(f)(x)
at_ints(f::Ints, x::Int) = compiled_for(f)(x)
doubled(x::Float64) = 2x
tripled(x::Int) = 3x
mutable struct Held; f::Function; end
@noinline held(h::Held) = h
handed(n::Int) = at_floats(Floats[doubled][1], Float64(n)) + at_ints(held(Held(tripled)).f::Ints, n)
# a replacement, laid as the library lays those of a standard library that is loaded after it
lay(mod, ex) = (TW._define!(mod, ex); TW._make_methods!())
# (name, what the session evaluates, whether the program is then refused)
const edits = [
    ("nothing", "nothing", false),
    ("a method", "Keeps.weigh(x::Float64) = Base.inferencebarrier(2x)", true),
    ("a more specific method", "Keeps.shown(x::Float64) = string(Base.inferencebarrier(1) + 1)", true),
    ("a method of Base", "Base.string(s::String, n::Int) = string(Base.inferencebarrier(1) + 1)", true),
    ("a membership", "@implement Keeps.Colour Keeps.Plain", true),
    ("a member's method", "Keeps.hue(r::Red)::Int = length(string(Base.inferencebarrier(1) + 1))", true),
    ("a member for another", "made(n::Int) = Colour[Tint(string(n)), Red(2)]", true),
    ("a replacement", "lay(Keeps, :(shown(x) = string(Base.inferencebarrier(1) + 1)))", true),
    ("a method over a replacement", "lay(Keeps, :(shown(x) = \"r\")); Keeps.shown(x::Float64) = string(Base.inferencebarrier(1) + 1)", true),
    ("a method over the build's", "Base.searchsortedfirst(v::Vector{Float64}, x::Float64) = length(string(Base.inferencebarrier(1) + 1))", true),
    # (asked for once under the general one: the table answers from its cache)
    ("a replacement more specific than one asked for", "lay(Keeps, :(shown(x) = \"r\")); verdict(main); lay(Keeps, :(shown(x::Float64) = string(Base.inferencebarrier(1) + 1)))", true),
    ("a replacement of a replaced", "lay(Base, :(string(s::String, n::Int) = string(Base.inferencebarrier(1) + 1)))", true),
]
# (name, a fault that refuses the program, its repair): the check after the repair is the check before the fault
const repairs = [
    ("a method", "Keeps.weigh(x::Float64) = Base.inferencebarrier(2x)", "Keeps.weigh(x::Float64) = 2x"),
    ("a loop's method", "Keeps.step(x::Int) = Base.inferencebarrier(x + 1)", "Keeps.step(x::Int) = x + 1"),
    ("a member for another", "made(n::Int) = Colour[Tint(string(n)), Red(2)]", "made(n::Int) = Colour[Tint(n), Red(2)]"),
]
# A rule taken out, in the compiler that the checks of this process run in
const breaks = Dict(
    "reads" => :(note_reads_program!(sv::AbsIntState, why::Symbol) = nothing),
    "members" => :(closed_read_members!(sv::AbsIntState, @nospecialize(X), cands::Vector{Any}) = nothing),
    # (a set's members compared by their number)
    "count" => quote
        function closed_outgrown()
            out = IdSet{MethodInstance}()
            for (mi, read) in closed_tables().members_read, (X, old) in read
                c = closed_candidates(X)
                c === nothing || length(c) == length(old) || push!(out, mi)
            end
            return out
        end
    end,
    # (an image's code taken as it is, whatever has been defined since)
    "edges" => :(Core.eval(ReinferUtils, quote
        verify_call(@nospecialize(sig), expecteds::Core.SimpleVector, i::Int, n::Int, world::UInt, fully_covers::Bool, matches::Vector{Any}, kept::Union{Nothing,MethodTable}) = (UInt(1), typemax(UInt))
        verify_invokesig(@nospecialize(invokesig), expected::Method, world::UInt, matches::Vector{Any}, kept::Union{Nothing,MethodTable}) = (UInt(1), typemax(UInt))
        verify_absence(@nospecialize(sig), world::UInt, matches::Vector{Any}) = (UInt(1), typemax(UInt))
    end)),
    # (kept code without the record of its calls)
    "records" => :(function call_record(x::Union{CodeInstance,InferenceResult})
        x isa CodeInstance && x.owner isa MethodTable && return nothing
        r = traverse_analysis_results(res -> res isa CallRecord ? res : nothing, x)
        return r isa CallRecord ? r : nothing
    end),
    # (a check's code rests on the last pass of inference alone)
    "passes" => :(closed_check_infers(interp::AbstractInterpreter) = false),
    # (the callers of what a round infers again are not sought)
    "callers" => :(closed_end_callers!(codes::Vector{Any}, stale::IdSet{Any}, world::UInt, owner::ClosedCheck) = nothing),
    "missing" => :(add_missing_edge!(edges::Vector{Any}, @nospecialize(atype)) = nothing),
)
function break_rule!(name)
    name == "" && return
    name == "nothing" && return Core.eval(TW, :(_a_no_asks_again() = false))
    name == "hidden" && return Core.eval(TW, :(_hidden_recursion(keep::CC.ClosedCheck, held::IdSet{Any}, world::UInt) = false))
    name == "replaced" && return Core.eval(TW, :(_end_what_it_replaces!(m::Method) = nothing))
    Core.eval(CC, breaks[name])
    unsafe_store!(cglobal(:jl_require_world, UInt), Base.get_world_counter())     # (the world the checks run in)
    name == "edges" && unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())   # (that in which images are validated)
end
verdict(f, T = (Vector{String},)) = (r = Base.invokelatest(fully_typed, f, T); (isfullytyped(r), sprint(show, MIME("text/plain"), r)))
from_nothing(f, T = (Vector{String},)) = (TW._drop_kept_checks!(); TW._KEEP_CHECKS[] = false; r = verdict(f, T); TW._drop_kept_checks!(); TW._KEEP_CHECKS[] = true; r)
# every code instance of the session's
function each_code(f)
    Base.visit(Core.methodtable) do m
        m isa Method || return
        for mi in Base.specializations(m)
            ci = isdefined(mi, :cache) ? mi.cache : nothing
            while ci !== nothing; f(ci); ci = isdefined(ci, :next) ? ci.next : nothing; end
        end
    end
end
# Code of three owners: the session's, what checks keep, a check's own. Which of them name code of another, in the image loaded and after
# two programs' checks: the session's names its own alone, what is kept names what is kept
function leaks()
    TW._build_base()                                       # (loads the image)
    owner(ci) = ci.owner === nothing ? :session : ci.owner === TW._BUILD_BASE ? :kept : ci.owner isa CC.ClosedCheck ? :check : :other
    for when in ("loaded", "checked", "dropped")
        when == "checked" && (verdict(main); verdict(other); Keeps.total([1.0]); Base.invokelatest(main, ["a"]))
        when == "dropped" && TW._drop_kept_checks!()
        n, mixed, read = Dict{Symbol,Int}(), Set{Any}(), 0
        each_code() do ci
            o = owner(ci); o === :other && return; n[o] = get(n, o, 0) + 1
            o === :kept && ci.max_world == typemax(UInt) && CC.get_ci_mi(ci).def.name === :paint && (read += 1)
            (isdefined(ci, :edges) && ci.max_world == typemax(UInt)) || return
            for e in ci.edges
                e isa Core.CodeInstance && owner(e) !== o && !(o === :check && owner(e) === :kept) && push!(mixed, (o, owner(e)))
            end
        end
        println(when, ": kept ", get(n, :kept, 0) > 0, ", a check's ", get(n, :check, 0) > 0, ", mixed ", collect(mixed), ", kept that read the members ", read)
    end
end
# The code of checks that still holds and rests on code of theirs that has ended: by its edges, through the callees inferred with constants, which are
# in no cache, or by a call of its tree
function rests_on_ended()
    live = Core.CodeInstance[]; found = String[]
    each_code(ci -> ci.owner isa CC.ClosedCheck && ci.max_world == typemax(UInt) && push!(live, ci))
    cached(ci) = ccall(:jl_mi_cache_has_ci, Cint, (Any, Any), CC.get_ci_mi(ci), ci) != 0
    for ci in live
        seen = Base.IdSet{Any}(); work = Any[ci]
        while !isempty(work)
            c = pop!(work); c in seen && continue; push!(seen, c)
            named = Any[e for e in c.edges if e isa Core.CodeInstance && e.owner === ci.owner]
            src = c.inferred; src isa Core.CodeInfo && for st in src.code
                Meta.isexpr(st, :(=)) && (st = st.args[2]); Meta.isexpr(st, :invoke) && st.args[1] isa Core.CodeInstance && push!(named, st.args[1])
            end
            for e in named
                if e.max_world != typemax(UInt); push!(found, string(CC.get_ci_mi(ci).specTypes, " on ", CC.get_ci_mi(e).specTypes))
                elseif !cached(e); push!(work, e); end
            end
        end
    end
    return length(live), found
end
if abspath(PROGRAM_FILE) == @__FILE__
    mode, name = ARGS
    break_rule!(get(ENV, "BREAK", ""))
    if mode == "write"
        verdict(Keeps.start)
        println(verdict(main)[1], " ", length(TW._LEFT), " left")
        exit()                                             # (its end writes the image)
    end
    if mode == "programs"
        kept = [verdict(f) for f in (main, other, main)]; none = [from_nothing(f) for f in (main, other, main)]
        println(kept == none ? "same" : "DIFFERENT", " ", first.(kept))
    elseif mode == "repaired"
        println("at first ", verdict(main)[1])
        said = Any[]
        for (what, fault, repair) in repairs
            include_string(Main, fault); f = verdict(main); include_string(Main, repair); push!(said, what => (f[1], verdict(main)))
        end
        for (what, (f, r)) in said; println(what, ": ", f ? "accepted" : "refused", ", repaired: ", r[1] ? "accepted" : "STILL REFUSED"); end
        println("the last as from nothing: ", said[end][2][2] == from_nothing(main))
    elseif mode == "raising"                               # (a refusal's text holds what raises, and where)
        kept = [verdict(Keeps.start), verdict(Keeps.start)]; none = from_nothing(Keeps.start)
        println(all(==(none), kept) ? "same" : "DIFFERENT", " ", none[1] ? "accepted" : "refused", " ", TW._LIST_LOADED[] !== nothing ? "loaded" : "NOT LOADED")
        print(none[2]); all(==(none), kept) || println("\n---- kept\n", kept[1][2])
    elseif mode == "hide" || mode == "hide both"           # (the end of a recursion whose types grow asked by itself; after it, its beginning and its end)
        verdict(Keeps.again, (NTuple{3,Float64},)); mode == "hide" || verdict(Keeps.both, (NTuple{2,Float64}, Tuple{Float64}))
        exit()
    elseif mode == "hidden"
        # (each as its name and its tuple's length, where that is known)
        kept_of() = (there = Set{String}(); each_code(function (ci)
            ci.owner === TW._BUILD_BASE && ci.max_world == typemax(UInt) || return
            mi = CC.get_ci_mi(ci); T = Base.unwrap_unionall(mi.specTypes).parameters[end]
            mi.def.module === Keeps && T isa DataType && T <: Tuple && isdispatchtuple(T) && push!(there, string(mi.def.name, fieldcount(T)))
        end); join(sort!(collect(there)), " "))
        TW._build_base(); TW._load_left!(); before = kept_of()
        kept = verdict(Keeps.grown, (Tuple{Float64},)); hid = kept_of()
        # (what hid the recursion is kept for no later question: not by one that makes it first)
        verdict(Keeps.again, (NTuple{3,Float64},)); after = kept_of(); twice = verdict(Keeps.grown, (Tuple{Float64},))
        none = from_nothing(Keeps.grown, (Tuple{Float64},))
        # (two parts of a refusal's text depend on what was asked before, on the base too: how it writes a call that follows from it, and the type it proposes,
        # which is that of a call the session compiled; inference compiles a call that it evaluates)
        texts(v) = (v[1], replace(v[2], r"because of it: .*|→ .*" => "")); same = texts(kept) == texts(twice) == texts(none)
        println(same ? "same" : "DIFFERENT", " ", none[1] ? "accepted" : "refused", " ", TW._LIST_LOADED[] !== nothing ? "loaded" : "NOT LOADED", "; kept before: ", before, "; then: ", hid, "; then: ", after)
        same || println(kept[1] ? "accepted" : "refused", "\n", kept[2], "\n---- from nothing\n", none[2])
    elseif mode == "leaks"
        leaks()
    elseif mode == "rounds"
        for (f, T) in ((handed, (Int,)), (main, (Vector{String},)), (other, (Vector{String},)))
            v = verdict(f, T); (n, found) = rests_on_ended()
            println(f, ": ", v[1] ? "accepted" : "refused", ", a check's code there ", n > 0, ", resting on ended code ", length(found)); foreach(println, found)
        end
    else
        (_, code, _) = only(e for e in edits if e[1] == name)
        mode == "within" && verdict(main)
        include_string(Main, code)
        kept = verdict(main); none = from_nothing(main)
        println(kept == none ? "same" : "DIFFERENT", " ", kept[1] ? "accepted" : "refused", " ", mode == "within" || TW._LIST_LOADED[] !== nothing ? "loaded" : "NOT LOADED")
        kept == none || println(kept[2], "\n---- from nothing\n", none[2])
    end
    flush(stdout); ccall(:_exit, Cvoid, (Cint,), 0)        # (nothing of an edited session is written)
end
