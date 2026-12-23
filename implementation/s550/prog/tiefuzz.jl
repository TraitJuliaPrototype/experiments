# E-947 (b): the test of a tie against every call. Random methods over a small universe (closed types, abstract types,
# traits, unions, intersections; two arguments), then one more, at a signature random or made of two that tie. Where the
# test says "only ambiguous calls", no call that had an answer may change it, and no call without a method may get one.
#     julia tiefuzz.jl <trials> <seed>
using TraitWorld, Random
const TW = TraitWorld; const Q = parse(Int, ARGS[1]); Random.seed!(parse(Int, ARGS[2]))
@trait X; @trait Y; @trait Z; @trait W <: X
abstract type P end; abstract type P1 <: P end
struct A <: P1 end; struct B <: P1 end; struct C <: P end; struct D end; struct E end; struct F end
@implement X A; @implement Y A; @implement Y B; @implement X C; @implement Z C; @implement W D; @implement Y D; @implement Z E; @implement X E; @implement Y C
const LEAF = Any[A, B, C, D, E, F]; const VALS = (A(), B(), C(), D(), E(), F())
const TOPS = Any[LEAF..., P, P1, X, Y, Z, W, X, Y, Z, Any, Union{A,D}, Union{A,Y}, Union{D,Z}, Union{P1,Z}, Core.All{X,Y}, Core.All{Y,Z}, Core.All{P,X}, Union{B,C}]
answer(f, a, b) = try Base.invokelatest(f, a, b) catch e; e isa MethodError || rethrow()
    isempty(TW._matches(Tuple{typeof(f), typeof(a), typeof(b)}, Base.get_world_counter())) ? :none : :ambiguous end
function main()
    yes = no = undecided = bad = tied = 0; k = 0
    while k < Q
        k += 1; f = Symbol(:f, k); sigs = Set{Any}()
        while length(sigs) < rand(3:6); push!(sigs, (rand(TOPS), rand(TOPS))); end
        @eval function $f end; ff = getfield(Main, f)
        for (i, (a, b)) in enumerate(sigs); try @eval $f(::$a, ::$b) = $i catch; end; end
        ms = collect(methods(ff)); n = if rand() < 0.8
            m, m2 = rand(ms), rand(ms); I = typeintersect(m.sig, m2.sig)
            I isa DataType && I !== Union{} ? (I.parameters[2], I.parameters[3]) : (rand(TOPS), rand(TOPS))
        else (rand(TOPS), rand(TOPS)) end
        n in sigs && continue
        sig = Tuple{typeof(ff), n...}
        before = [answer(ff, a, b) for a in VALS, b in VALS]
        said = TW._only_ambiguous(sig, nothing, Base.get_world_counter())
        try Core.eval(Main, :($f(::$(n[1]), ::$(n[2])) = 0)) catch; continue; end
        after = [answer(ff, a, b) for a in VALS, b in VALS]
        changed = [before[i] for i in eachindex(before) if before[i] !== after[i]]
        only = all(==(:ambiguous), changed)
        tied += any(==(:ambiguous), before)
        if said
            yes += 1
            only || (bad += 1; println("WRONG: ", sigs, " + ", n, ": ", before, " -> ", after))
        elseif only && any(==(0), after); undecided += 1
        else no += 1 end
    end
    println("trials ", Q, ", with a tie ", tied, "; said to break ties only ", yes, ", wrong ", bad, "; refused ", no, " and rightly, refused though it takes ambiguous calls only (undecided) ", undecided)
end
redirect_stderr(devnull) do; main(); end
