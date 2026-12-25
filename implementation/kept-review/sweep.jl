# sweep.jl <first seed> <count> [edits]: one side of `sides.sh`, by SIDE=keep|never: generated programs, asked about.
# A seed makes a module: functions that call each other, in cycles and at growing tuples, at constants, by `invoke`, by `return_type`, inside a guarded block, and
# that read a trait's members, a membership, a `const`; and four entries that differ in the members they make and the errors they raise. Each entry is asked about, and the
# first again. With `edits`: a definition is changed between two questions, two entries are asked, the change is undone, and one is asked again; four changes a seed.
# Written of each question: the verdict, and the type, the exception's type and the effects of each instance that is kept (or held by the check that keeps nothing).
using TraitWorld, Random; get(ENV, "PATCH", "") == "1" && include(joinpath(@__DIR__, "fix951.jl"))
const TW = TraitWorld; const CC = Core.Compiler
const STAGE = isdefined(TW, :_KEEP_CHECKS)
# (finding 950: the walk over the reached code infers instances without end; ENDS=1 takes that part out, so that the sweep can go on)
STAGE && get(ENV, "ENDS", "") == "1" && Core.eval(TW, :(_reached_codes(keep::CC.ClosedCheck, mi::Core.MethodInstance, world::UInt, interp::CC.AbstractInterpreter) = _reached_codes(keep, mi, world, nothing)))
# the control (BREAK=notes): no read of the program is noted, so what one program's check found is kept for every program: `sides.py` must then print VERDICT
STAGE && get(ENV, "BREAK", "") == "notes" && (Core.eval(CC, :(note_reads_program!(sv::AbsIntState, why::Symbol) = nothing)); unsafe_store!(cglobal(:jl_require_world, UInt), Base.get_world_counter()))
const HEAD = quote
    using TraitWorld
    @trait Animal begin
        legs(::Self)::Int
    end
    struct Dog; n::Int; end
    legs(d::Dog)::Int = d.n
    @implement Animal Dog
    struct Pet{T}; x::T; end
    legs(::Pet{T}) where {T} = 4::Int
    @implement Animal Pet{T} where {T}
    struct Cow; end                                           # (no member, until an edit)
    legs(::Cow)::Int = 4
    struct Oops <: Exception; msg::String; end
    struct Ouch{T} <: Exception; x::T; end
    const R = Ref{Animal}(Dog(1))
    const XS = Animal[]
    loud(::Dog) = 1; loud(::Pet{Int}) = 1; loud(::Pet{String}) = Base.inferencebarrier(1) + 1; loud(::Pet{Float64}) = 1.5; loud(::Cow) = "moo"
    soft(x) = 1; soft(x::Int) = 2; soft(x::Animal) = 3
    plain(x::Int) = x + 1; plain(x::Tuple) = length(x); plain(x) = 0
    const LIMIT = 4
    kind(::Type{T}) where {T} = T <: Animal ? 1 : "no"
    said(e::Oops) = 1; said(e::Ouch) = e.x; said(e) = 0
end
const TYPES = [:Int, :(Tuple{Int}), :(Tuple{Int,Int}), :(Dog), :(Pet{Int}), :Cow]
pick(r, xs) = xs[rand(r, 1:length(xs))]
const PURE = Ref(false)      # (a function that asks nothing of the program itself: most, so that there is code to keep)
function ex(r, nf, d)
    c = rand(r, 1:26); while PURE[] && c in (12, 13, 14, 15, 16, 19, 20); c = rand(r, 1:26); end; f = Symbol(:f, rand(r, 1:nf)); e() = ex(r, nf, d - 1)
    d <= 0 && return PURE[] ? pick(r, [:n, 1, :(plain(t)), 1.0, :(plain(n)), :(string(n))]) : pick(r, [:n, 1, :(said(1)), :(plain(t)), :(loud(R[])), :(loud(R[])), :(legs(R[])), 1.0, :(plain(n))])
    c <= 3 && return :($f(t, n - 1))
    c == 4 && return :(t isa Tuple && length(t) < LIMIT ? $f((t..., 1), n) : $(e()))
    c == 5 && return :(@noinline $f(t, n - 1))
    c == 6 && return :(@inline $f(1, n - 1))
    c == 7 && return :($f(t, $(rand(r, 0:3))))
    c == 8 && return :(length(Vector{Core.Compiler.return_type($f, Tuple{$(pick(r, TYPES)), Int})}(undef, 0)))
    c == 9 && return :((v = Vector{Core.Compiler.return_type($f, Tuple{$(pick(r, TYPES)), Int})}(undef, n); isempty(v) ? $(e()) : v[1]))
    c == 10 && return :(try $(e()) catch err; said(err) end)
    c == 11 && return :(invoke($f, Tuple{Any,Int}, t, n - 1))
    c == 12 && return :(kind($(pick(r, TYPES))))
    c == 13 && return :(t isa Animal ? $(e()) : $(e()))
    c == 14 && return :(loud(R[]))
    c == 15 && return :(sum(legs, XS; init = 0))
    c == 16 && return :((s = 0; for x in XS; s += loud(x); end; s))
    c == 17 && return :(n > $(rand(r, 0:3)) ? $(e()) : $(e()))
    c == 18 && return :(map(x -> $f(x, n - 1), (1, t)))
    c == 19 && return :(hasmethod($(pick(r, [:legs, :loud, :said])), Tuple{$(pick(r, [TYPES; :Oops]))}) ? $(e()) : $(e()))
    c == 20 && return :(soft($(pick(r, [:(R[]), :t, :(Cow())]))))
    c == 21 && return :((x = $(e()); x isa Int ? x : 0))
    c == 22 && return :(plain($(e())))
    c == 23 && return :((y = $(e()); for i in 1:n; y = $f(y, i); end; y))
    c == 24 && return :(plain($(e())) + plain($(e())))
    c == 25 && return :(n == 7 ? throw(Oops("a")) : $(e()))
    return :((t, $(e()))[2])
end
function program(seed)
    r = Xoshiro(seed); nf = rand(r, 4:9); q = Any[HEAD.args...]
    for i in 1:nf
        PURE[] = rand(r) < 0.75; f = Symbol(:f, i); push!(q, :($f(t, n::Int) = n == 0 ? $(ex(r, nf, 0)) : $(ex(r, nf, rand(r, 2:4)))))
        rand(r) < 0.3 && push!(q, :($f(t::$(pick(r, TYPES)), n::Int) = $(ex(r, nf, 2))))
    end
    for (k, make, raise) in ((1, :(Pet(1)), nothing), (2, :(Pet("a")), :(Ouch("b"))), (3, :(Pet(1.5)), :(Ouch(1))), (4, nothing, nothing))
        a = Symbol(:f, rand(r, 1:nf)); b = Symbol(:f, rand(r, 1:nf)); x = pick(r, [1, :((1,)), :(Dog(1))])
        push!(q, :(function $(Symbol(:main, k))(args::Vector{String})
            n = length(args)
            $(make === nothing ? nothing : :(n > 3 && (R[] = $make; push!(XS, $make))))
            $(raise === nothing ? nothing : :(n > 9 && throw($raise)))
            y = $a($x, n); y isa Int && println(y + 1)
            n > 2 && plain($b(1, n)) > 2 && return 1
            return 0
        end))
    end
    m = Module(Symbol(:G, seed)); for e in q; Core.eval(m, e); end
    return m, nf, q
end
g(m, s) = Base.invokelatest(getglobal, m, s)
ask(m, s) = Base.invokelatest(fully_typed, g(m, s), (Vector{String},))
# (the calls refused, without what follows the order of inference: finding 863)
decides(r) = (isfullytyped(r), length(r.raising) > 0)
says(r) = (length(r.refusals), length(r.raising), length(r.nomethods))
facts(ci) = (ci.rettype, ci.exctype, ci.ipo_purity_bits, isdefined(ci, :rettype_const) ? ci.rettype_const : nothing)
shows(x) = (string(x[1]), string(x[2]), x[3], string(x[4]))
function code(m, want)                                        # the instances of the module's methods with holding code of an owner
    out = Dict{Any,Any}()
    for s in names(m; all = true, imported = false)
        Base.invokelatest(isdefined, m, s) || continue
        f = g(m, s); f isa Function || continue
        for me in Base.invokelatest(methods, f), mi in Base.specializations(me)
            ci = isdefined(mi, :cache) ? mi.cache : nothing
            while ci !== nothing
                want(ci) && ci.max_world == typemax(UInt) && !haskey(out, mi) && (out[mi] = ci)
                ci = isdefined(ci, :next) ? ci.next : nothing
            end
        end
    end
    return out
end
# SIDE=keep|never: this process only asks, and writes what it finds: `keep` as a session does, `never` with nothing kept from its first question on, each
# question after a drop. `sides.py` compares the two. (Never both in one process: finding 954.)
const SIDE = ENV["SIDE"]; const STEP = Ref(0)
SIDE == "never" && STAGE && (TW._KEEP_CHECKS[] = false)
function side(seed, m, s, what)
    SIDE == "never" && TW._drop_kept_checks!()
    r = ask(m, s); d = decides(r); base = Base.invokelatest(getglobal, TW, :_BUILD_BASE)
    want(ci) = SIDE == "keep" && STAGE ? ci.owner === base : ci.owner isa CC.ClosedCheck       # (on the base, what its check holds from question to question)
    push!(FOUND, (STEP[] += 1, s, what, d, Any[(mi, facts(ci)) for (mi, ci) in code(m, want)]))
    return nothing
end
# (written after the seed: an edit of a method of Base's breaks the printing)
const FOUND = Any[]
function tell(seed)
    clean(x) = first(replace(x, '\n' => ' ', '\t' => ' '), 300)
    for (n, s, what, d, own) in FOUND
        println("Q\t$seed\t$n\t$s\t$what\t$(d[1])\t$(d[2])")
        for (mi, a) in own; x = shows(a); me = mi.def; println("I\t$seed\t$n\t", clean(string(mi.specTypes, " of ", me.sig)), "\t", clean(x[1]), "\t", clean(x[2]), "\t", x[3], "\t", clean(x[4])); end
    end
    empty!(FOUND)
end
compare(xs...) = Base.invokelatest(side, xs...)      # (in the world of the program's names)
const EDITS = [
    ("a more specific method", :(plain(x::Tuple{Int}) = Base.inferencebarrier(1) + 1), :delete),
    ("a method replaced", :(plain(x::Int) = Base.inferencebarrier(x) + 1), :(plain(x::Int) = x + 1)),
    ("a membership", :(@implement Animal Cow), nothing),
    ("a member's method", :(loud(::Dog) = Base.inferencebarrier(1) + 1), :(loud(::Dog) = 1)),
    ("a const", :(const LIMIT = 2), :(const LIMIT = 4)),
    ("a method deleted", :(Base.delete_method(which(soft, (Int,)))), :(soft(x::Int) = 2)),
    ("a method over a set", :(soft(x::Dog) = Base.inferencebarrier(3) + 1), :delete),
    ("a const read through a type", :(const TINY = 1), nothing),
    ("an error's handler", :(said(e::Oops) = Base.inferencebarrier(1) + 1), :(said(e::Oops) = 1)),
    ("a set's own method", :(kind(::Type{Dog}) = 1.0), :delete),
    ("a method for Base's", :(Base.length(x::Tuple{Int,Int}) = Base.inferencebarrier(2) + 1), :delete),
]
function edits(seed, m, r)
    for (what, e, undo) in shuffle(r, EDITS)[1:4]
        s = Symbol(:main, rand(r, 1:4)); s2 = Symbol(:main, rand(r, 1:4)); SIDE == "never" || ask(m, s2)
        w = Base.get_world_counter(); before = undo === :delete ? Set(Base.invokelatest(all_methods, m)) : nothing
        Core.eval(m, e); compare(seed, m, s, what); compare(seed, m, s2, what)
        SIDE == "never" || ask(m, s2)
        if undo === :delete; for x in Base.invokelatest(all_methods, m); x in before || Base.delete_method(x); end
        elseif undo !== nothing; Core.eval(m, undo); end
        undo === nothing || compare(seed, m, s2, string(what, ", undone"))
    end
end
all_methods(m) = [x for s in names(m; all = true) if isdefined(m, s) && getglobal(m, s) isa Function && !(s in (:eval, :include)) for x in methods(getglobal(m, s))] ∪ collect(methods(length, (Tuple{Int,Int},)))
first_, count_ = parse(Int, ARGS[1]), parse(Int, ARGS[2]); with = get(ARGS, 3, "")
for seed in first_:first_+count_-1
    (m, nf, q) = program(seed); println(stderr, "seed ", seed); STEP[] = 0; TW._drop_kept_checks!()
    try
        if with == "edits"; edits(seed, m, Xoshiro(seed)); else
            for (i, s) in enumerate(shuffle(Xoshiro(seed), [:main1, :main2, :main3, :main4, :main1])); compare(seed, m, s, "$(i-1) others"); end
        end
    catch err; println("ERROR seed $seed: ", first(sprint(showerror, err, catch_backtrace()), 1500)); end
    (Base.invokelatest(tell, seed); println("END\t$seed")); flush(stdout)
end
ccall(:_exit, Cvoid, (Cint,), 0)
