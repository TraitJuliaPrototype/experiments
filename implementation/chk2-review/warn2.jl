# rule 6: may the session's warning stand where the raise should? Each line: what, what the run gives, what was said. Engine on.
using TraitWorld, Logging
struct Sink <: AbstractLogger; said::Vector{String}; end
Logging.min_enabled_level(::Sink) = Logging.Warn; Logging.shouldlog(::Sink, a...) = true
Logging.handle_message(s::Sink, l, m, a...; k...) = (push!(s.said, string(m)); nothing)
module P
using TraitWorld
@enforce_fully_typed @trait_module
export same, kw, app, appany, keep, viahelper, S, sval, cap, mk
same(v::Vector{T}) where {T} = isequal(v[1], v[2])
kw(x::Int; by::Vector{T} = [1]) where {T} = isequal(by[1], by[1])
function app(f::Callable{Tuple{Int}, Any}, x::Int)::Bool; f(x) === nothing; end
function keep(f::Callable{Tuple{Int}, Int}, x::Int)::Int; f(x); end
helper(v::Vector{T}) where {T} = isequal(v[1], v[1])
viahelper(v::Vector{T}) where {T} = helper(v)
struct S{T}; x::T; end
sval(s::S{T}) where {T} = isequal(s.x, s.x)
mk(x::T) where {T} = S{T}(x)
end
module W                       # its check fails: it only warns
using TraitWorld
@warn_not_fully_typed @trait_module
export wsame, bad
wsame(v::Vector{T}) where {T} = isequal(v[1], v[2])
bad(x::Int) = x + "a"
end
module Plain
struct Holder; x::Any; end
Base.isequal(a::Holder, b::Holder) = isequal(a.x, b.x)
leaves(x::Int) = (r = Ref{Any}(x); r[] + 1)
end
module Q                       # an entry that uses Plain itself, assumed
using TraitWorld
import ..Plain
@enforce_fully_typed @trait_module
export viaplain
viaplain(x::Int) = @assume Plain.leaves(x)::Int
end
module Late                    # passes; a plain package's later method breaks its verdict
using TraitWorld
@enforce_fully_typed @trait_module
export late
late(v::Vector{T}) where {T} = isequal(v[1], v[1])
end
using .P, .W, .Q, .Late
one(x) = first(replace(string(x), r"\s+" => " "), 330)
function case(what, f)
    out = map(1:2) do _
        s = Sink(String[]); r = with_logger(() -> try repr(Base.invokelatest(f)) catch e; string("RAISES ", nameof(typeof(e))) end, s); (r, s.said)
    end
    println(what, "\t", out[1][1], " / ", out[2][1], "\twarned ", length(out[1][2]), "/", length(out[2][2]), isempty(out[1][2]) ? "" : "\t" * one(out[1][2][1]))
end
case("undeclared: Vector{Any}", () -> P.same(Any[1, 2]))
case("undeclared: Vector{Real}", () -> P.same(Real[1, 2.0]))
case("undeclared: Vector{Vector{Any}}", () -> P.same([Any[1], Any[1]]))
case("undeclared: Vector{Tuple{Any,Int}}", () -> P.same(Tuple{Any,Int}[(1, 1), (1, 1)]))
case("undeclared: Vector{Pair{Any,Any}}", () -> P.same(Pair{Any,Any}[1 => 1, 1 => 1]))
case("undeclared: Vector{Ref{Any}}", () -> P.same([Ref{Any}(1), Ref{Any}(1)]))
case("undeclared: Vector{Dict{String,Any}}", () -> P.same([Dict{String,Any}("a" => 1), Dict{String,Any}("a" => 1)]))
case("undeclared: in a union, Vector{Union{Nothing,Vector{Any}}}", () -> P.same(Union{Nothing,Vector{Any}}[Any[1], Any[1]]))
case("undeclared: a keyword's type", () -> P.kw(1; by = Any[1]))
case("undeclared: a struct's parameter", () -> P.sval(P.S{Any}(1)))
case("undeclared: through a helper", () -> P.viahelper(Any[1, 1]))
case("undeclared: a helper that is no entry", () -> P.helper(Any[1, 1]))
case("undeclared: a named tuple", () -> P.same(NamedTuple{(:a,),Tuple{Any}}[(a = 1,), (a = 1,)]))
case("undeclared: a tuple of Any inside a struct type", () -> P.sval(P.S{Tuple{Any}}((1,))))
case("a plain type with an Any field", () -> P.same([Plain.Holder(1), Plain.Holder(1)]))
case("a plain function in a Callable box, result Any", () -> P.app(Plain.leaves, 1))
case("a plain function in a Callable box, result Int", () -> P.keep(Plain.leaves, 1))
case("a session's function in a Callable box", () -> P.keep(x -> (Ref{Any}(x)[] + 1), 1))
case("a package whose check failed, at Any", () -> W.wsame(Any[1, 2]))
case("a package whose check failed, at a plain type", () -> W.wsame([Plain.Holder(1), Plain.Holder(1)]))
case("an assumption on a plain package", () -> Q.viaplain(1))
Core.eval(Plain, :(struct Z; x::Int; end)); Core.eval(Plain, :(Base.isequal(a::Vector{Z}, b::Vector{Z}) = (Ref{Any}(1)[] + 1) == 2)); 
case("a plain package's method at its own type", () -> Late.late([[Plain.Z(1)]]))
Core.eval(Plain, :(Base.isequal(a::Z, b::Z) = (Ref{Any}(1)[] + 1) == 2))
case("after a plain package's later method at a type it owns", () -> Late.late([Plain.Z(1)]))
case("the same through same", () -> P.same([Plain.Z(1), Plain.Z(1)]))
