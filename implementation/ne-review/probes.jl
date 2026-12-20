# The review of the new engine (2026-12-20): probes of the bounds engine's soundness. Each probe is a module of the
# shapes of the Fable review's §5.1 (a type told apart at the stand-in), checked three ways:
#   (a) `check_bounds(M)` on the module defined plain (`@trait_module`, its exported functions the entries);
#   (b) the module's end with the engine on and `@enforce_fully_typed` (the path a package takes);
#   (c) run time: a call at a type under the bound, which shows whether the accepted code fails there.
# A probe "holds" (a defect of the engine) where (a) or (b) accepts and (c) raises at a type under the bound.
#     julia --startup-file=no --project=<TraitWorld ne3 tree> probes.jl [ids...]
using TraitWorld
const B = TraitWorld.Bounds
inner(e) = (while e isa LoadError; e = e.error; end; e)
short(e; n = 260) = first(replace(sprint(showerror, e), r"\s+" => " "), n)
want = Set(ARGS)
println("probes: julia ", Base.GIT_VERSION_INFO.commit_short, ", TraitWorld ",
        readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`), ", node ", gethostname())

function show_report(rep)
    for v in rep.verdicts
        println("    ", v.method.name, " => ", v.verdict, "   rt = ", v.rt)
        for f in v.faults
            println("        fault ", f.kind, ": ", first(replace(string(f.what), r"\s+" => " "), 220), " (", basename(string(f.file)), ":", f.line, ")")
        end
        for f in v.residuals
            println("        residual: ", first(string(f.what), 160))
        end
    end
end
function runtime(expr::String)
    try
        v = Base.invokelatest(include_string, Main, expr)
        return "returns " * repr(v)
    catch e
        return "RAISES " * short(inner(e); n = 160)
    end
end
const PASSES = Ref(0)
function probe(id, way, src, rts::Vector{String}; enforce = true)
    (isempty(want) || id in want) || return
    println("\n=== ", id, ": ", way)
    P = "P_" * id
    include_string(Main, replace(src, "MODNAME" => P, "@ENFORCE" => ""))
    M = getglobal(Main, Symbol(P))
    rep = Base.invokelatest(check_bounds, M)
    Base.invokelatest(show_report, rep)
    ok = Base.invokelatest(B.passes, rep)
    println("  (a) check_bounds: ", ok ? "ACCEPTS" : "REFUSES")
    if enforce
        bounds_engine!(true)
        r = try
            include_string(Main, replace(src, "MODNAME" => "E_" * id, "@ENFORCE" => "@enforce_fully_typed"))
            "ACCEPTS (the module is defined)"
        catch e
            "REFUSES: " * short(inner(e))
        finally
            bounds_engine!(false)
        end
        println("  (b) at the module's end, engine on, enforce: ", r)
    end
    for ex in rts
        ex = replace(ex, "MODNAME" => P)
        println("  (c) run time: ", ex, "  ->  ", runtime(ex))
    end
end

# ---------------------------------------------------------------------------------------------------------------- folds
probe("S1", "T === Int at a static parameter folds at the stand-in", raw"""
module MODNAME
using TraitWorld
@ENFORCE @trait_module
export s1
function s1(x::T)::Int where {T}
    return T === Int ? "an int" : 1
end
end
""", ["MODNAME.s1(1.5)", "MODNAME.s1(1)"])

probe("S2", "typeof(x) === Int folds at the stand-in", raw"""
module MODNAME
using TraitWorld
@ENFORCE @trait_module
export s2
function s2(x::T)::Int where {T}
    return typeof(x) === Int ? "an int" : 1
end
end
""", ["MODNAME.s2(1)"])

probe("S3", "v isa Vector{Int} at v::Vector{T}: the branch's type is the intersection at the stand-in", raw"""
module MODNAME
using TraitWorld
@ENFORCE @trait_module
export s3
function s3(v::Vector{T})::Int where {T}
    if v isa Vector{Int}
        return "a vector of Int"
    end
    return 1
end
end
""", ["MODNAME.s3([1, 2])"])

probe("S4", "z isa Tuple{Int,Int} at z = (x, 1): a type holding a stand-in", raw"""
module MODNAME
using TraitWorld
@ENFORCE @trait_module
export s4
function s4(x::T)::Int where {T}
    z = (x, 1)
    if z isa Tuple{Int,Int}
        return "two ints"
    end
    return 1
end
end
""", ["MODNAME.s4(1)"])

probe("S5", "x isa B at x::A: two variables' stand-ins do not meet", raw"""
module MODNAME
using TraitWorld
@ENFORCE @trait_module
export s5
function s5(x::A, y::B)::Int where {A, B}
    if x isa B
        return "same type"
    end
    return 1
end
end
""", ["MODNAME.s5(1, 2)"])

probe("S6", "x::Integer (a typeassert) at the stand-in: the rest of the method is dead", raw"""
module MODNAME
using TraitWorld
@ENFORCE @trait_module
export s6
function s6(x::T)::Int where {T}
    y = x::Integer
    return y isa Int ? "an int" : 1
end
end
""", ["MODNAME.s6(1)", "MODNAME.s6(\"a\")"])

probe("S7", "W7{T} (apply_type) at a bounded parameter: the rest of the method is dead", raw"""
module MODNAME
using TraitWorld
@ENFORCE @trait_module
export s7
struct W7{X <: Real}
    x::X
end
function s7(x::T)::Int where {T}
    W = W7{T}
    return "after W7"
end
end
""", ["MODNAME.s7(1)", "MODNAME.s7(\"a\")"])

probe("S8", "Core.sizeof(T) at the stand-in's type object folds", raw"""
module MODNAME
using TraitWorld
@ENFORCE @trait_module
export s8
function s8(x::T)::Int where {T}
    return Core.sizeof(T) === 0 ? 1 : "not size 0"
end
end
""", ["MODNAME.s8(1)"])

probe("S9", "fieldtype(T, 1) at the stand-in's type object", raw"""
module MODNAME
using TraitWorld
@ENFORCE @trait_module
export s9
function s9(x::T)::Int where {T}
    F = fieldtype(T, 1)
    return "after fieldtype"
end
end
""", ["MODNAME.s9(1 + 2im)"])

probe("S10", "isdefined(T, :instance) at the stand-in's type object", raw"""
module MODNAME
using TraitWorld
@ENFORCE @trait_module
export s10
function s10(x::T)::Int where {T}
    return isdefined(T, :instance) ? "a singleton" : 1
end
end
""", ["MODNAME.s10(nothing)"])

# ------------------------------------------------------------------------------- the split's arms at an abstract type
probe("N1", "the module's own function split: an arm at an abstract type is read at the type, not a stand-in", raw"""
module MODNAME
using TraitWorld
@ENFORCE @trait_module
export n1
gn(x) = 1
gn(x::Real) = hn(x)
hn(x::Integer) = 2
function n1(x::T)::Int where {T}
    return gn(x)
end
end
""", ["MODNAME.n1(1.5)"])

probe("N2", "the same: a field read in the arm at an abstract type", raw"""
module MODNAME
using TraitWorld
@ENFORCE @trait_module
export n2
gq(x) = 1
gq(x::Real) = (getfield(x, :num); 2)
function n2(x::T)::Int where {T}
    return gq(x)
end
end
""", ["MODNAME.n2(1.5)"])

probe("N3", "control: the same call at an open value under Real is refused (no method for some type)", raw"""
module MODNAME
using TraitWorld
@ENFORCE @trait_module
export n3
hn(x::Integer) = 2
function n3(x::T)::Int where {T <: Real}
    return hn(x)
end
end
""", ["MODNAME.n3(1.5)"])

# ------------------------------------------------------------------------------------- calls left to dispatch, max_methods
probe("G1", "the module's own function at Any (an element of Vector{Any}): no rule for a call left to dispatch", raw"""
module MODNAME
using TraitWorld
@ENFORCE @trait_module
export g1
g9(x::Int) = 1
function g1(v::Vector{Any})::Int
    return g9(v[1])
end
end
""", ["MODNAME.g1(Any[\"s\"])"])

probe("M1", "max_methods: first at a four-member union is Any (4 methods > 3); the own call at Any is not refused", raw"""
module MODNAME
using TraitWorld
@ENFORCE @trait_module
export m1, H1m
struct H1m
    u::Union{Char,Float64,Int,String}
end
gsym(s::Symbol) = 1
function m1(h::H1m)::Int
    return gsym(first(h.u))
end
end
""", ["MODNAME.m1(MODNAME.H1m(1))"])

probe("M1c", "control: the same at a two-member union (Julia's result exact): refused, no method takes the call", raw"""
module MODNAME
using TraitWorld
@ENFORCE @trait_module
export m1c, H1c
struct H1c
    u::Union{Char,Int}
end
gsym(s::Symbol) = 1
function m1c(h::H1c)::Int
    return gsym(first(h.u))
end
end
""", ["MODNAME.m1c(MODNAME.H1c(1))"])

# --------------------------------------------------------------------------------- tests by methods (asked: applicable)
probe("A1", "hasmethod with the types as a tuple value: not an open value", raw"""
module MODNAME
using TraitWorld
@ENFORCE @trait_module
export a1
function a1(x::T)::Int where {T}
    return hasmethod(sin, (T,)) ? 1 : 2
end
end
""", ["MODNAME.a1(1)"])

# ------------------------------------------------------------------------------------------------ the world and the caches
if isempty(want) || "W1" in want
    println("\n=== W1: a check again in a later world (an unrelated method defined): the narrowed arm's fresh stand-in")
    include_string(Main, raw"""
    module P_W1
    using TraitWorld
    @trait_module
    export w1
    gw(x, y) = 1
    gw(x::Real, y::Real) = x isa Int ? "an int" : 2
    function w1(x::T)::Int where {T}
        return gw(x, x)
    end
    end
    """)
    r1 = Base.invokelatest(check_bounds, P_W1)
    Base.invokelatest(show_report, r1)
    println("  first check, world ", Base.get_world_counter(), ": ", Base.invokelatest(B.passes, r1) ? "ACCEPTS" : "REFUSES")
    include_string(Main, "__w1_unrelated() = 1")
    r2 = Base.invokelatest(check_bounds, P_W1)
    Base.invokelatest(show_report, r2)
    println("  second check, world ", Base.get_world_counter(), " (nothing of P_W1 changed): ", Base.invokelatest(B.passes, r2) ? "ACCEPTS" : "REFUSES")
    include_string(Main, "__w1_unrelated2() = 1")
    Base.invokelatest(B.reset!)
    r3 = Base.invokelatest(check_bounds, P_W1)
    println("  third check after reset! (the verdict cache emptied, the global tables kept): ", Base.invokelatest(B.passes, r3) ? "ACCEPTS" : "REFUSES")
    println("  run time: P_W1.w1(1) -> ", runtime("P_W1.w1(1)"))
end

if isempty(want) || "E1" in want
    println("\n=== E1: an edit after the module's end (L1's shape), engine on: is the later method checked?")
    bounds_engine!(true)
    include_string(Main, raw"""
    module E_E1
    using TraitWorld
    @enforce_fully_typed @trait_module
    export pickl
    helper(x) = x
    function pickl(x::T)::T where {T}
        return helper(x)
    end
    end
    """)
    println("  the module's end: accepted")
    r = try
        include_string(Main, "@eval E_E1 helper(x::Int) = \"an int\""); "ACCEPTS (the method stays)"
    catch e
        "REFUSES: " * short(inner(e))
    end
    bounds_engine!(false)
    println("  the edit, engine on: ", r)
    println("  run time: E_E1.pickl(1) -> ", runtime("E_E1.pickl(1)"))
    include_string(Main, raw"""
    module C_E1
    using TraitWorld
    @enforce_fully_typed @trait_module
    export pickl
    helper(x) = x
    function pickl(x::T)::T where {T}
        return helper(x)
    end
    end
    """)
    r = try
        include_string(Main, "@eval C_E1 helper(x::Int) = \"an int\""); "ACCEPTS"
    catch e
        "REFUSES: " * short(inner(e); n = 120)
    end
    println("  control, the present engine: the same edit: ", r)
end

if isempty(want) || "O1" in want
    println("\n=== O1: Z1's shape with a passing module checked in between (PASSED and RESIDUALS keyed by moduleroot = Main)")
    bounds_engine!(true)
    include_string(Main, raw"""
    module O1A
    using TraitWorld
    @warn_not_fully_typed @trait_module
    export fa
    struct Q; a::Int; end
    fa(x::Int)::Int = ga(Q(x))
    ga(q::Q) = q.a + undefined_o1(q)
    end
    """)
    println("  O1A (warn mode): PASSED[Main] = ", get(B.PASSED, Main, nothing))
    include_string(Main, raw"""
    module O1C
    using TraitWorld
    @enforce_fully_typed @trait_module
    export fc
    fc(x::Int)::Int = x + 1
    end
    """)
    println("  O1C (enforce, passes): PASSED[Main] = ", get(B.PASSED, Main, nothing))
    r = try
        include_string(Main, raw"""
        module O1B
        using TraitWorld, ..O1A
        @enforce_fully_typed @trait_module
        export hb
        hb(x::Int)::Int = fa(x) + 1
        end
        """); "ACCEPTS"
    catch e
        "REFUSES: " * short(inner(e))
    end
    bounds_engine!(false)
    println("  O1B (calls O1A's fa at Int, O1A refused): ", r)
    println("  run time: O1B.hb(1) -> ", runtime("O1B.hb(1)"))
end
println("\nprobes done")
