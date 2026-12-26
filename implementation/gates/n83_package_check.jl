# Gate (W-192 FT-4; traits §14.3, compiler §2.7): the package check refuses.
# - a small fully typed package in `@enforce_fully_typed @trait_module` ends with no fault: its entries, checked in one
#   closed check of a package at its end, are fully typed; an edit after its end that fails is refused, and its
#   method does not exist;
# - one module per rule, each with one violation, in `@enforce_fully_typed @trait_module`: rules 5 to 10 and 12 to 16,
#   each refused with its message (at the module's end, or at the definition for the cheap rules 6, 10 and 12);
# - the review of G-6's composing claim (writeup/reviews/2026-12-09-aot-composing-goal.md §6): P1 (rule 16: a trait
#   with no member checks the code after its operation), P2 and P6 (rule 7), P3 (rule 13) refused; P4 and P5 pass the
#   package's check (P4's refusal is a program's, P5's ambiguity rule 17's, stage FT-5);
# - `@warn_not_fully_typed @trait_module` reports and refuses nothing; `check_fully_typed(M)` returns the report for a
#   plain module.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n83_package_check.jl
using Test, TraitWorld
const TW = TraitWorld

# the error a module's evaluation raises, unwrapped; nothing where it ends
function outcome(ex)
    # (a module given in a `quote` block: the module expression itself, which is evaluated at the top level)
    while Meta.isexpr(ex, :block)
        ex = only(filter(a -> !(a isa LineNumberNode), ex.args))
    end
    try
        Core.eval(Main, ex)
        return nothing
    catch e
        while e isa LoadError
            e = e.error
        end
        return e
    end
end
msg(e) = e === nothing ? "" : sprint(showerror, e)
const ENGINE = isdefined(TW, :Bounds) && TW.Bounds.use_bounds()
# (what the bounds engine writes in place of the present check's words)
const WORDS = Dict("rule 7" => "nomethod", "unresolved call" => "left to dispatch", "rule 14" => "undeclared function at an open value",
                   "has no method" => "nomethod", "rule 16" => "left to dispatch")
function refused(name, ex, needles...)
    t = @elapsed e = outcome(ex)
    m = msg(e)
    println(rpad(name, 6), " ", e === nothing ? "ENDED (not refused)" : string(nameof(typeof(e))), " in ", round(t; digits = 1),
            " s: ", first(replace(m, "\n" => " | "), 600))
    @test e !== nothing
    for n in needles
        @test occursin(ENGINE ? get(WORDS, n, n) : n, m)
    end
    return e
end

# --- a fully typed package ends with no fault ---------------------------------------------------------------------------
t = @elapsed e = outcome(quote
module Good
using TraitWorld
@enforce_fully_typed @trait_module
export Col, clen, cget, cput!, copy1!, mymap, swap!, Tab, describe, ncells
@trait Col{T} begin
    T = eltype(Self)
    clen(c::Col)::Int
    cget(c::Col{T}, i::Int)::T
    cput!(c::Col{T}, x::T)::Nothing
end
@implement Col{T} Vector{T} where {T} begin
    clen(c) = length(c)
    cget(c, i) = c[i]
    cput!(c, x) = (push!(c, x); nothing)
end
function copy1!(c::Col{T})::Nothing where {T}; cput!(c, cget(c, 1)); end
function mymap(f::Dynamic{Callable{Tuple{T}, S}}, v::Vector{T})::Vector{S} where {T, S}   # S bound by the box at a stated signature (traits §9)
    out = Vector{S}(undef, length(v))
    for i in eachindex(v)
        out[i] = f(v[i])
    end
    return out
end
function swap!(v::Vector{T}, i::Int, j::Int)::Vector{T} where {T}
    v[i], v[j] = v[j], v[i]
    return v
end
struct Tab
    cols::Vector{Col}
    n::Int
end
describe(t::Tab)::String = string("a table of ", t.n, " rows")
function ncells(t::Tab)::Int
    k = 0
    for c in t.cols
        k += clen(c)
    end
    return k
end
end
end)
println("Good: ", e === nothing ? "ended" : msg(e), " (", round(t; digits = 1), " s)")
@test e === nothing
r = check_fully_typed(Main.Good; own = true)
show(stdout, MIME"text/plain"(), r); println()
@test isfullytyped(r)
@test length(r.methods) >= 8
@test any(c -> any(x -> occursin("rests on Base's", x), c.rests_on), r.methods)   # rule 14's residual, listed

# an edit after the module's end, checked alone: refused, and the method does not exist
Core.eval(Main.Good, :(export total_bad2))
e2 = outcome(:(Good.eval(Meta.parse("function total_bad2(c::Col{T})::T where {T}; cget(c, 1) + cget(c, 2); end"))))
println("edit: ", first(replace(msg(e2), "\n" => " | "), 300))
@test e2 isa TW.PackageCheckError
@test !isdefined(Main.Good, :total_bad2) || isempty(methods(Main.Good.total_bad2))

# --- one violation per rule -----------------------------------------------------------------------------------------
refused("rule5", quote module R5
    using TraitWorld
    @enforce_fully_typed @trait_module
    export f5
    f5(x::Int) = x + 1
end end, "rule 5", "no declared signature")

e = refused("rule6", quote module R6
    using TraitWorld
    @enforce_fully_typed @trait_module
    export f6
    f6(v::Vector{Real})::Int = length(v)
end end, "rule 6", "Vector{Real}")
@test e isa TW.DeclarationError
@test !isdefined(Main, :R6) || !isdefined(Main.R6, :f6) || isempty(methods(Main.R6.f6))   # the definition does not exist

refused("rule7", quote module R7
    using TraitWorld
    @enforce_fully_typed @trait_module
    export Col7, clen7, cget7, total7
    @trait Col7{T} begin
        T = eltype(Self)
        clen7(c::Col7)::Int
        cget7(c::Col7{T}, i::Int)::T
    end
    @implement Col7{T} Vector{T} where {T} begin
        clen7(c) = length(c)
        cget7(c, i) = c[i]
    end
    function total7(c::Col7{T})::T where {T}; (s = cget7(c, 1); for i in 2:clen7(c); s = s + cget7(c, i); end; s); end
end end, "rule 7", "total7", "+")

refused("rule8", quote module R8
    using TraitWorld
    @enforce_fully_typed @trait_module
    export S8
    struct S8
        data::AbstractVector
    end
end end, "rule 8", "AbstractVector")

refused("rule9", quote module R9
    using TraitWorld
    @enforce_fully_typed @trait_module
    export f9
    f9(x::Int)::Int = Base.inferencebarrier(x) + 1
end end, "f9", "unresolved call")

Core.eval(Main, :(module Own10; using TraitWorld; export g10; @declare g10(x::Int)::Int; g10(x::Int) = x; end))
e = refused("rule10", quote module R10
    using TraitWorld
    @enforce_fully_typed @trait_module
    struct S10; end
    Main.Own10.g10(x::S10) = 1                    # a method outside every declared signature of another's function
end end, "g10", "declared signature")

refused("rule12", quote module R12
    using TraitWorld
    @enforce_fully_typed @trait_module no_pirates = false
end end, "no_pirates")

# (the bounds engine reads `summary` at the box: it returns a `String` at every value, and nothing is left to refuse)
ENGINE || refused("rule13", quote module R13
    using TraitWorld
    @enforce_fully_typed @trait_module
    export X13, val13, H13, use13
    @trait X13 begin
        val13(x::X13)::Float64
    end
    struct H13
        x::X13
    end
    use13(h::H13)::String = summary(h.x)       # a value known by its trait, to Base's undeclared `summary`
end end, "rule 13", "summary")

Core.eval(Main, :(module Dep14; first14(v) = v[1]; end))
refused("rule14", quote module R14
    using TraitWorld
    @enforce_fully_typed @trait_module
    export h14
    function h14(v::Vector{T})::T where {T}; Main.Dep14.first14(v); end
end end, "rule 14", "first14")

refused("rule15", quote module R15
    using TraitWorld
    @enforce_fully_typed @trait_module
    export f15
    f15(x::Int)::Int = x + "a"
end end, "f15", "has no method")

# rule 15's stand-in clause: `sum` over an open type with no `zero`, in Base's frames, is the package's
refused("rule15s", quote module R15s
    using TraitWorld
    @enforce_fully_typed @trait_module
    export s15
    function s15(v::Vector{T})::T where {T}; sum(v); end
end end, "s15", "has no method")

# rule 16, its half for arguments: two values read from a place, each opened at a type of its own (rule 7's existential)
refused("rule16", quote module R16
    using TraitWorld
    @enforce_fully_typed @trait_module
    export Col16, n16, get16, put16!, Tab16, mix16!
    @trait Col16{T} begin
        T = eltype(Self)
        n16(c::Col16)::Int
        get16(c::Col16{T}, i::Int)::T
        put16!(c::Col16{T}, x::T)::Nothing
    end
    @implement Col16{T} Vector{T} where {T} begin
        n16(c) = length(c)
        get16(c, i) = c[i]
        put16!(c, x) = (push!(c, x); nothing)
    end
    struct Tab16
        cols::Vector{Col16}
    end
    mix16!(t::Tab16)::Nothing = put16!(t.cols[1], get16(t.cols[2], 1))
end end, "rule 16", "put16!")

# --- the review's P1 to P6 --------------------------------------------------------------------------------------------
# P1: a trait with no member; the operation's call is typed by its declared result, so the code after it is checked
refused("P1", quote module P1
    using TraitWorld
    @enforce_fully_typed @trait_module
    export X1, val1, use1
    @trait X1 begin
        val1(x::X1)::Float64
    end
    hole(v) = Base.inferencebarrier(v) + 1
    use1(x::X1)::Float64 = hole(val1(x))
end end, "use1", "unresolved call")

refused("P2", quote module P2
    using TraitWorld
    @enforce_fully_typed @trait_module
    export Col2, clen2, cget2, total2
    @trait Col2{T} begin
        T = eltype(Self)
        clen2(c::Col2)::Int
        cget2(c::Col2{T}, i::Int)::T
    end
    @implement Col2{T} Vector{T} where {T} begin
        clen2(c) = length(c)
        cget2(c, i) = c[i]
    end
    total2(c::Col2{T}) where {T} = (s = cget2(c, 1); for i in 2:clen2(c); s = s + cget2(c, i); end; s)
end end, "total2")

# P3: the package's function that is no operation and not declared, at a value known by the trait (rule 13; rule 5 too)
refused("P3", quote module P3
    using TraitWorld
    @enforce_fully_typed @trait_module
    export X3, val3, describe3, use3
    @trait X3 begin
        val3(x::X3)::Float64
    end
    describe3(x::X3) = val3(x)
    use3(x::X3)::Float64 = describe3(x) + 1.0
end end, "rule 5", "describe3")

# P4: the contract's `Any` state: the package's code passes; the review's refusal is a program's, at the member
e = outcome(quote module P4
    using TraitWorld
    @enforce_fully_typed @trait_module
    export tot4
    tot4(xs::Iterable{Float64})::Float64 = (s = 0.0; for x in xs; s += x; end; s)
end end)
println("P4     ", e === nothing ? "ended" : msg(e))
@test e === nothing

# P5: package A alone passes; the ambiguity at a member of two packages' traits is rule 17's (FT-5)
e = outcome(quote module P5A
    using TraitWorld
    @enforce_fully_typed @trait_module
    export X5, v5, g5, use5
    @trait X5 begin
        v5(x::X5)::Float64
    end
    @declare g5(x::X5)::Float64
    g5(x::X5) = v5(x)
    use5(x::X5)::Float64 = g5(x) + 1.0
end end)
println("P5A    ", e === nothing ? "ended" : msg(e))
@test e === nothing

# P6: a family's own implementation reads the member's open parameter (rule 7: `Float64` at a value of an open type)
refused("P6", quote module P6
    using TraitWorld
    @enforce_fully_typed @trait_module
    export Shp6, area6, Fam6
    @trait Shp6 begin
        area6(s::Shp6)::Float64
    end
    struct Fam6{T}
        x::T
    end
    area6(f::Fam6) = Float64(f.x)
    @implement Shp6 Fam6{T} where {T}
end end, "area6", "Float64")

# --- warn mode reports; a plain module gets the report on request ---------------------------------------------------
e = outcome(quote module W1
    using TraitWorld
    @warn_not_fully_typed @trait_module
    export w1
    w1(x::Int) = x + "a"
end end)
@test e === nothing
r = check_fully_typed(Main.W1)
@test !isfullytyped(r)
module Plain
export p1
p1(x) = x + 1
end
r = check_fully_typed(Plain)
@test r.mode === :off && !isfullytyped(r)
println("n83_package_check: OK")
