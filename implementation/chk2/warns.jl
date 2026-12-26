# warns.jl : what a session does where the compiler leaves a call to run time in code in `@enforce_fully_typed`. An entry the package's check passed, called at
# any types, runs and says nothing: full typing was settled at the module's check (finding 908). A method of a function of the module defined after that check
# is settled by its own, where it is defined; a helper that no entry reaches is not checked and raises. So does a method's own mode; a module whose check did not pass asks. Engine on. Prints a line per case, `right` or `WRONG`.
using TraitWorld, Logging
struct Sink <: AbstractLogger; said::Vector{String}; end
Logging.min_enabled_level(::Sink) = Logging.Warn; Logging.shouldlog(::Sink, a...) = true
Logging.handle_message(s::Sink, l, m, a...; k...) = (push!(s.said, string(m)); nothing)
module P
using TraitWorld
@enforce_fully_typed @trait_module
export shown, same, double
shown(n::Int)::String = try n > 0 ? "right" : throw(DomainError(n)) catch e; sprint(showerror, e) end      # (the caught error is a `DomainError`, or what `>` raises: a program's errors are known)
(same(v::Vector{T})::Bool) where {T} = isequal(v[1], v[2])
function double(x::T)::T where {T<:FloatLike}; return x + x; end
end
module Own
using TraitWorld
@enforce_fully_typed left(v::Vector{Any}) = v[1] + v[2]
end
module Plain                                    # (a member whose package no check read; its `+` leaves its value to dispatch)
using TraitWorld
export Loose
const K = Ref{Any}(0.0)
struct Loose <: Real; v::Float64; end
Base.:+(a::Loose, b::Loose)::Loose = Loose(a.v + b.v + K[])
for f in (:-, :*, :/); @eval Base.$f(a::Loose, b::Loose)::Loose = Loose($f(a.v, b.v)); end
Base.:-(a::Loose)::Loose = Loose(-a.v); Base.:<(a::Loose, b::Loose)::Bool = a.v < b.v; Base.:<=(a::Loose, b::Loose)::Bool = a.v <= b.v
Base.isless(a::Loose, b::Loose)::Bool = isless(a.v, b.v); Base.:(==)(a::Loose, b::Loose)::Bool = a.v == b.v; Base.isequal(a::Loose, b::Loose)::Bool = isequal(a.v, b.v)
Base.hash(a::Loose, h::UInt)::UInt = hash(a.v, h); Base.zero(::Type{Loose})::Loose = Loose(0.0); Base.one(::Type{Loose})::Loose = Loose(1.0)
Base.convert(::Type{Loose}, x::Float64) = Loose(x); Base.convert(::Type{Loose}, x::Int) = Loose(Float64(x))
Base.abs(a::Loose)::Loose = Loose(abs(a.v)); Base.isnan(a::Loose)::Bool = isnan(a.v); Base.sqrt(a::Loose)::Loose = Loose(sqrt(a.v)); Base.eps(a::Loose)::Loose = Loose(eps(a.v)); Base.typemax(::Type{Loose})::Loose = Loose(Inf)
@implement FloatLike Loose
end
using .P, .Plain
function case(what, f, want, says = nothing)
    out = map(1:2) do _
        s = Sink(String[]); r = with_logger(() -> try repr(Base.invokelatest(f)) catch e; string("raises ", nameof(typeof(e))) end, s); (r, s.said)
    end
    ok = out[1][1] == want && out[2][1] == want && (says === nothing ? isempty(out[1][2]) : any(contains(says), out[1][2])) && isempty(out[2][2])
    println(ok ? "right" : "WRONG", "\t", what, "\t", out[1][1], "\twarnings ", length(out[1][2]), " then ", length(out[2][2]), isempty(out[1][2]) ? "" : string("\t", first(replace(out[1][2][1], r"\s+" => " "), 420)))
end
Core.eval(P, :(shown(n::Int32) = try n > 0 ? "right" : throw(DomainError(n)) catch e; sprint(showerror, e) end))
Core.eval(P, :(same(v::Vector{T}, k::Int) where {T} = isequal(v[1], v[2])))
Core.eval(P, :(function double(x::T, y::T)::T where {T<:FloatLike}; return x + y; end))
Core.eval(P, :(helper(v::Vector{T}) where {T} = isequal(v[1], v[2])))
module Unsettled                                # (its check does not pass, and says so)
using TraitWorld
@warn_not_fully_typed @trait_module
public first_of
first_of(v::Vector{Int})::Int = (w = Any[v[1]]; w[1] + 1)
end
case("an entry that passed, its caught error known", () -> P.shown(0), repr("DomainError with 0:\n"))
case("the same at a type that is no declared type", () -> P.same(Any[1, 1]), "true")
case("an entry that passed, at a type of a package no check read", () -> P.double(Plain.Loose(1.0)), repr(Plain.Loose(2.0)))
case("an entry that passed, at a declared type", () -> P.double(1.5), "3.0")
case("defined after the check, a call left to run time", () -> P.shown(Int32(0)), repr("DomainError with 0:\n"))
case("defined after the check, at a type that is no declared type", () -> P.same(Any[1, 1], 1), "true")
case("defined after the check, at a type of a package no check read", () -> P.double(Plain.Loose(1.0), Plain.Loose(1.0)), repr(Plain.Loose(2.0)))
case("defined after the check, a helper no entry reaches", () -> P.helper(Any[1, 1]), "raises NotFullyTypedError")
case("a module whose check did not pass", () -> Unsettled.first_of([1]), "2", "not fully typed")
case("a method's own mode", () -> Own.left(Any[1, 2]), "raises NotFullyTypedError")
