# Gate (stage ode, E-987, finding 917; traits §3.3, §14.1): a declared field of a box, `x.u` at `x::View{U, T}`, read and written where the trait's
# parameters are open: its type is the declaration's, in those parameters. A field not declared, a write to a `@const` one and a write of
# another type are refused.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n299_box_fields_at_open_parameters.jl
include("ode_programs.jl")
const VIEW = """
export View, state_of, at, stop!, late!, half!, keep!
@trait View{U, T} begin
    @const u::U
    t::T
    done::Bool
    dt::Float64
    last::Union{Nothing, T}
end
"""
right("read and written", ["W" => VIEW * """
state_of(x::View{U, T}) where {U, T} = x.u
at(x::View{U, T}, v::Vector{T}) where {U, T} = (v[1] = x.t; nothing)
stop!(x::View{U, T}) where {U, T} = (x.done = true; nothing)
late!(x::View{U, T}, t::T) where {U, T} = (x.t = t; x.last = t; nothing)
half!(x::View{U, T}) where {U, T} = (x.dt = 1; x.dt / 2)
keep!(x::View{U, T}, v::Vector{T}) where {U, T} = (l = x.last; l === nothing || push!(v, l); nothing)
""", "M" => """
export I
mutable struct I; const u::Vector{Int}; t::Float32; done::Bool; dt::Float64; last::Union{Nothing, Float32}; end
@implement View{Vector{Int}, Float32} I
"""], "let i = I([7], 1.0f0, false, 0.0, nothing), v = [0.0f0]
    at(i, v); stop!(i); late!(i, 2.0f0); keep!(i, v)
    state_of(i) == [7] && v == [1.0f0, 2.0f0] && i.done && i.t == 2.0f0 && half!(i) == 0.5
end")
prog(b) = ["W" => VIEW * b]
wrong("a field of open type added to a number", "W", r"\+", prog("state_of(x::View{U, T}) where {U, T} = x.t + 1"))
wrong("a field not declared", "W", r"nofield", prog("state_of(x::View{U, T}) where {U, T} = x.nofield"))
wrong("a write to a constant field", "W", r"const", prog("late!(x::View{U, T}, u::U) where {U, T} = (x.u = u; nothing)"))
wrong("a write of another parameter's type", "W", r"convert", prog("late!(x::View{U, T}, u::U) where {U, T} = (x.t = u; nothing)"))
wrong("a write of a text", "W", r"convert", prog("stop!(x::View{U, T}) where {U, T} = (x.dt = \"a\"; nothing)"))
wrong("the union taken for its variable", "W", r"push!|convert|Nothing", prog("keep!(x::View{U, T}, v::Vector{T}) where {U, T} = (push!(v, x.last); nothing)"))
# An item of a `Vector{Src{U}}` given to the module's own function or constructor: some member under the trait, one for each place.
const WRAP = """
export Src, take, Twice, Con, wrap!, first_two
@trait Src{U} begin; take(s::Src{U}, i::Int)::U; end
struct Con{U}; u::U; end
take(s::Con{U}, i::Int) where {U} = s.u
@implement Src{U} Con{U} where {U}
struct Twice{U, S <: Src{U}}; s::S; n::Int; end
take(s::Twice{U}, i::Int) where {U} = take(s.s, i * s.n)
@implement Src{U} Twice{U,S} where {U,S}
wrap!(out::Vector{Src{U}}, xs::Vector{Src{U}}) where {U} = (for x in xs; push!(out, Twice(x, 2)); push!(out, Twice(x, 3)); end; nothing)
"""
right("each item wrapped", ["S" => WRAP, "V" => "import ..S: take\nexport Idx\nstruct Idx; end\ntake(s::Idx, i::Int) = i\n@implement Src{Int} Idx"],
    "(out = Src{Int}[]; wrap!(out, Src{Int}[Con(7), Idx()]); sum(x -> take(x, 5), out) == 39)")
wrong("two items taken for one type", "S", r"same|no method", ["S" => WRAP * "export g\nsame(a::T, b::T) where {T} = 1\ng(xs::Vector{Src{U}}) where {U} = same(xs[1], xs[2])"])
wrong("an item asked for more than the trait states", "S", r"length|no method", ["S" => WRAP * "export g\nsz(a) = length(a)\ng(xs::Vector{Src{U}}) where {U} = sz(xs[1])"])
wrong("what is made of one item given for another's", "S", r"put|no method|convert", ["S" => WRAP * "export g\nput(a::Vector{T}, b::T) where {T} = (a[1] = b; nothing)\ng(xs::Vector{Src{U}}) where {U} = put([Twice(xs[1], 2)], Twice(xs[2], 2))"])
# A function in a struct's parameter under `Callable`: Julia's `push!` of the struct calls none of it.
const EVENTS = """
export Ev, Fun, Late, enter!, enter_any!, fire
@trait Ev{U} begin; fire(e::Ev{U}, u::U)::Nothing; end
struct Fun{U, F <: Callable{Tuple{U},Nothing}}; f::F; end
Fun{U}(f::Callable{Tuple{U},Nothing}) where {U} = Fun{U,typeof(f)}(f)
fire(e::Fun{U}, u::U) where {U} = (e.f(u); nothing)
@implement Ev{U} Fun{U,F} where {U,F}
struct Late; f::Callable; end
enter!(v::Vector{Ev{U}}, e::Late) where {U} = (push!(v, Fun{U}(e.f::Callable{Tuple{U},Nothing})); nothing)
enter!(v::Vector{Ev{U}}, e::Fun{U}) where {U} = (push!(v, e); nothing)
enter!(v::Vector{Ev{U}}, e) where {U} = throw(ArgumentError("no event"))
enter_any!(v::Vector{Ev{U}}, e) where {U} = enter!(v, e)
"""
right("a function kept, entered at its signature", ["E" => EVENTS],
    "(s = Ref(0); v = Ev{Int}[]; enter_any!(v, Late(u -> (s[] += u; nothing))); enter_any!(v, Fun{Int}(u -> (s[] += 10u; nothing))); foreach(e -> fire(e, 2), v); s[] == 22)")
wrong("entered without its signature", "E", r"Fun|no method", ["E" => EVENTS * "export g\ng(v::Vector{Ev{U}}, e::Late) where {U} = (push!(v, Fun{U}(e.f)); nothing)"])
wrong("the function kept called at another type", "E", r"call|method", ["E" => EVENTS * "export g\nbad(e::Fun{U}, x) where {U} = (e.f(x); nothing)\ng(v::Vector{Ev{U}}, e) where {U} = e isa Fun{U} ? bad(e, 1) : nothing"])
done("n299_box_fields_at_open_parameters")
