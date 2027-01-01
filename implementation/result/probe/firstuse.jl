# What a user reads at a wrong member of a pattern: each case declares a pattern, makes a wrong member and uses it; printed is where the fault is said and
# the first lines of it. Run on the stage and on the trial without the check at first use (`result-nocheck`); nocheck.sh prints both beside each other.
using TraitWorld
const CASES = [
"a result outside the declared one" => ("@trait P begin; op(x::P)::Int; end; struct B{T}; v::T; end; op(b::B) = b.v; @implement P B{T} where {T}; use(x::P) = op(x) + 1", "use(B(\"a\"))"),
"a result not proved, and right" => ("@trait P begin; op(x::P)::Int; end; struct B{T}; v::Any; t::T; end; op(b::B) = b.v; @implement P B{T} where {T}; use(x::P) = op(x) + 1", "use(B(1, 2))"),
"no method for an operation" => ("@trait P begin; op(x::P)::Int; end; struct B{T}; v::T; end; op(b::B{Int}) = b.v; @implement P B{T} where {T}; use(x::P) = op(x) + 1", "use(B(\"a\"))"),
"no method for an operation, a use that does not call it" => ("@trait P begin; op(x::P)::Int; q(x::P)::Int; end; struct B{T}; v::T; end; op(b::B{Int}) = b.v; q(b::B) = 1; @implement P B{T} where {T}; use(x::P) = q(x)", "use(B(\"a\"))"),
"a declared field of another type" => ("@trait P begin; @const v::Int; end; struct B{T}; v::T; end; @implement P B{T} where {T}; use(x::P) = x.v", "use(B(\"a\"))"),
"the same, read at the known type" => ("@trait P begin; @const v::Int; end; struct B{T}; v::T; end; @implement P B{T} where {T}; use(x::P) = x.v; known(b::B) = use(b)", "known(B(\"a\"))"),
"a parameter out of its bound" => ("@trait P{N<:Number} begin; op(x::P{N})::N; end; struct B{T}; v::T; end; op(b::B) = b.v; @implement P{T} B{T} where {T}; use(x::P) = op(x)", "use(B(\"a\"))"),
"a parameter out of its bound, the trait named bare" => ("@trait P{N<:Number} begin; @const v::N; end; struct B{T}; v::T; end; @implement P B{T} where {T}; use(x::P) = 1", "use(B(\"a\"))"),
"a parameter that nothing determines" => ("@trait P{N} begin; op(x::P{N})::N; end; struct B{T}; v::T; end; op(b::B{Int}) = 1; @implement P B{T} where {T}; use(x::P) = 1", "use(B(\"a\"))"),
"a parameter whose equation gives another" => ("@trait P{N} begin; N = eltype(Self); op(x::P{N})::N; end; struct B{T}; v::T; end; Base.eltype(::Type{B{T}}) where {T} = Float64; op(b::B) = b.v; @implement P{T} B{T} where {T}; use(x::P{N}) where {N} = N", "use(B(1))"),
"that member of a bounded trait, no operation called" => ("@trait P{N<:Number} begin; op(x::P{N})::N; end; struct B{T}; v::T; end; op(b::B) = b.v; @implement P{T} B{T} where {T}; use(x::P) = 1", "use(B(\"a\"))"),
"two sources that disagree on a parameter" => ("@trait P{N} begin; @const v::N; op(x::P{N})::N; end; struct B{T}; v::Float64; t::T; end; op(b::B) = b.t; @implement P{T} B{T} where {T}; use(x::P{N}) where {N} = (N, x.v)", "use(B(1.5, 2))"),
"a supertrait's operation missing" => ("@trait S begin; su(x::S)::Int; end; @trait P <: S begin; op(x::P)::Int; end; struct B{T}; v::T; end; op(b::B) = 1; su(b::B{Int}) = 1; @implement P B{T} where {T}; use(x::P) = op(x)", "use(B(\"a\"))"),
"a struct used before its `@implement`" => ("@trait P begin; op(x::P)::Int; end; struct B <: P; v::Int; end; use(x::P) = op(x)", "use(B(1))"),
"a subtype of an abstract member, an operation missing" => ("@trait P begin; op(x::P)::Int; end; abstract type A <: P end; @implement P A; struct B <: A; end; use(x::P) = op(x)", "use(B())"),
"`iterate`'s state outside `iterstate`" => ("import Base: iterate; import TraitWorld.BaseTraits: iterstate, Iterable; struct B{T}; v::T; end; iterate(b::B, s::Int = 1) = s > 2 ? nothing : (b.v, s + 1); Base.eltype(::Type{B{T}}) where {T} = T; iterstate(::Type{<:B}) = String; @implement Iterable{T} B{T} where {T}; use(x::Iterable) = (n = 0; for _ in x; n += 1; end; n)", "use(B(1))"),
"`HasTLength` with an unknown `IteratorSize`" => ("import Base: iterate, length; import TraitWorld.BaseTraits: Iterable; struct B{T}; v::T; end; length(b::B) = 2; Base.IteratorSize(::Type{<:B}) = Base.SizeUnknown(); iterate(b::B, s::Int = 1) = s > 2 ? nothing : (b.v, s + 1); @implement Base.HasTLength{Int} B{T} where {T}; use(x::Base.HasTLength) = length(x)", "use(B(1))"),
"`@enforce_concrete_only` at a field that is not concrete" => ("@trait P{N} begin; @enforce_concrete_only; @const v::N; end; struct B{T}; v::T; end; @implement P{T} B{T} where {T}; use(x::P) = 1", "use(B{Any}(1))"),
]
say(e) = (s = split(sprint(showerror, e), '\n'); join(strip.(s[1:min(end, 3)]), " / ")[1:min(end, 400)])
for (k, (name, (decl, use))) in enumerate(CASES)
    M = Module(Symbol(:C, k)); Core.eval(M, :(using TraitWorld))
    r = try include_string(M, decl); nothing catch e; "at the declaration: " * say(e isa LoadError ? e.error : e) end
    r === nothing && (r = try "no error: " * repr(include_string(M, use)) catch e; "at the use: " * say(e isa LoadError ? e.error : e) end)
    println("CASE\t", name, "\t", r)
end
