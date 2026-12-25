# cases.jl: kept results under edits (the gates n283 to n287). `including` it defines the program and the edits; as a program,
#     julia --project=<TraitWorld tree> cases.jl across|within <edit>
# asks for the program's verdict after the edit and prints it: with what earlier checks left, or, with SIDE=never, from nothing (sides.jl). A gate runs both and
# compares what they print (`both` in sessions.jl), but for the lines that begin with `#`, which are of the one side.
# - across: the edit comes before the session's first check, which loads the image that an earlier session's checks left (`write`);
# - within: the edit comes between two checks of one session.
# BREAK=<name>: a rule taken out of the running compiler (`breaks`), under which a gate must fail.
using TraitWorld, Keeps
const TW = TraitWorld
include(joinpath(@__DIR__, "sides.jl"))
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
# recursions at growing types, whose end inference does not find (finding 950): a tuple that nests; the same beside a cycle through a second method; a
# reference that nests; a list whose type says its length
module Walks
f(t, n::Int) = n == 0 ? 0 : f((t,), n - 1)
one(args::Vector{String}) = (println(f(1, length(args))); 0)
aux(t::Int, n::Int) = 0
aux(t, n::Int) = n > 5 ? 1 : g(t, n - 1)
g(t, n::Int) = n == 0 ? 0 : n == 3 ? aux(t, n) : g((t,), n - 1)
two(args::Vector{String}) = (println(g(1, length(args))); 0)
k(t, n::Int) = n == 0 ? 0 : k(Ref(t), n - 1)
three(args::Vector{String}) = (println(k(1, length(args))); 0)
struct Node{T}; v::Int; t::T; end
grow(l, n::Int) = n == 0 ? total(l) : grow(Node(n, l), n - 1)
total(::Nothing) = 0; total(l::Node) = l.v + total(l.t)
four(args::Vector{String}) = (println(grow(nothing, length(args))); 0)
end
# two callers of one call at a constant: the second takes the first's answer, and must take what that read of the program (finding 951): the members of a set
# (`members`), and a member that an operation's result makes (`results`). Then the program is edited so that only the second is left
module Notes
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
@trait Shade begin
    depth(::Self)::Int
end
@trait Maker begin
    made(::Self)::Shade
end
struct Dog; n::Int; end
legs(d::Dog)::Int = d.n
@implement Animal Dog
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Dark{T}; x::T; end
depth(p::Dark{T}) where {T} = 1
@implement Shade Dark{T} where {T}
struct Press; n::Int; end
made(p::Press)::Shade = Dark(p.n)
@implement Maker Press
loud(d::Dog) = 1
loud(d::Pet) = (Base.inferencebarrier(1) + 1)::Int
deep(d::Dark) = 1
Base.@constprop :aggressive look(a::Vector{Animal}, k::Int) = k == 1 ? loud(a[1]) : k == 2 ? length(string(k)) : 0
@noinline one(v::Vector{Animal}) = look(v, 1)
@noinline two(v::Vector{Animal}) = look(v, 1)
Base.@constprop :aggressive press(a::Vector{Maker}, k::Int) = k == 1 ? shown(made(a[1])) : k == 2 ? length(string(k)) : 0
@noinline shown(s::Shade) = deep(s)
@noinline first_(v::Vector{Maker}) = press(v, 1)
@noinline second_(v::Vector{Maker}) = press(v, 1)
members(args::Vector{String}) = (v = Animal[Dog(1)]; println(Core.stdout, one(v)::Int); println(Core.stdout, two(v)::Int); 0)
results(args::Vector{String}) = (v = Maker[Press(1)]; println(Core.stdout, first_(v)::Int); println(Core.stdout, second_(v)::Int); 0)
end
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
    # (who takes an answer from the inference cache takes none of its notes; the notes of one kind: the results)
    "notes" => :(take_notes!(sv::AbsIntState, answer::InferenceResult) = nothing),
    "missing" => :(add_missing_edge!(edges::Vector{Any}, @nospecialize(atype)) = nothing),
)
function break_rule!(name)
    name == "" && return
    name == "nothing" && return Core.eval(TW, :(_a_no_asks_again() = false))
    # (each instance without code is inferred, whether an answer of it was taken or not)
    name == "walk" && return Core.eval(TW, quote
        function _reached_codes(keep::CC.ClosedCheck, mi::Core.MethodInstance, world::UInt, interp::CC.AbstractInterpreter)
            seen, work = IdSet{Any}(), Any[mi]
            while !isempty(work)
                m = pop!(work); m in seen && continue; push!(seen, m); cis = _check_codes(keep, m, world)
                if isempty(cis) && m.def isa Method && !_is_membership_method(m.def)
                    Base.invoke_in_typeinf_world(CC.typeinf_ext, interp, m, CC.SOURCE_MODE_NOT_REQUIRED); cis = _check_codes(keep, m, world)
                end
                for ci in cis, e in ci.edges; e isa Core.CodeInstance && (e = CC.get_ci_mi(e)); e isa Core.MethodInstance && push!(work, e); end
            end
            return _reached_codes(keep, mi, world, nothing)
        end
    end)
    name == "hidden" && return Core.eval(TW, :(_hidden_recursion(keep::CC.ClosedCheck, held::IdSet{Any}, world::UInt) = false))
    name == "replaced" && return Core.eval(TW, :(_end_what_it_replaces!(m::Method) = nothing))
    Core.eval(CC, breaks[name])
    unsafe_store!(cglobal(:jl_require_world, UInt), Base.get_world_counter())     # (the world the checks run in)
    name == "edges" && unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())   # (that in which images are validated)
end
verdict(f, T = (Vector{String},)) = (r = Base.invokelatest(fully_typed, f, T); (isfullytyped(r), sprint(show, MIME("text/plain"), r)))
# (`show`: what of the text is compared)
function says(f, T = (Vector{String},); show = identity)
    before_question(); v = verdict(f, T)
    println(f, ": ", v[1] ? "accepted" : "refused", "\n", show(v[2])); return v
end
loaded() = println("# ", TW._LIST_LOADED[] !== nothing ? "loaded" : "NOT LOADED")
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
        foreach(says, (main, other, main))
    elseif mode == "repaired"
        says(main)
        for (what, fault, repair) in repairs
            include_string(Main, fault); println(what); says(main; show = _ -> ""); include_string(Main, repair); says(main)
        end
    elseif mode == "raising"                               # (a refusal's text holds what raises, and where)
        says(Keeps.start); says(Keeps.start); loaded()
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
        # (two parts of a refusal's text depend on what was asked before, on the base too: how it writes a call that follows from it, and the type it proposes,
        # which is that of a call the session compiled; inference compiles a call that it evaluates)
        texts(t) = replace(t, r"because of it: .*|→ .*" => "")
        says(Keeps.grown, (Tuple{Float64},); show = texts); hid = kept_of()
        # (what hid the recursion is kept for no later question: not by one that makes it first)
        says(Keeps.again, (NTuple{3,Float64},); show = _ -> ""); after = kept_of(); says(Keeps.grown, (Tuple{Float64},); show = texts)
        loaded(); println("# kept before: ", before, "; then: ", hid, "; then: ", after)
    elseif mode == "walk"
        says(getglobal(Walks, Symbol(name)))
    elseif mode == "notes"
        f = getglobal(Notes, Symbol(name)); says(f)
        Core.eval(Notes, name == "members" ? :(members(args::Vector{String}) = (v = Animal[Dog(1)]; push!(v, Pet("a")); println(Core.stdout, two(v)::Int); 0)) :
            :(begin results(args::Vector{String}) = (v = Maker[Press(1)]; println(Core.stdout, second_(v)::Int); 0); deep(d::Dark) = (Base.inferencebarrier(1) + 1)::Int end))
        says(f)
    elseif mode == "leaks"
        leaks()
    elseif mode == "rounds"
        for (f, T) in ((handed, (Int,)), (main, (Vector{String},)), (other, (Vector{String},)))
            v = verdict(f, T); (n, found) = rests_on_ended()
            println(f, ": ", v[1] ? "accepted" : "refused", ", a check's code there ", n > 0, ", resting on ended code ", length(found)); foreach(println, found)
        end
    else
        (_, code, _) = only(e for e in edits if e[1] == name)
        mode == "within" && (before_question(); verdict(main))
        include_string(Main, code); says(main); mode == "within" || loaded()
    end
    flush(stdout); ccall(:_exit, Cvoid, (Cint,), 0)        # (nothing of an edited session is written)
end
