# cases.jl: the sweep's cases, as text (E-988). A case is a route (which later definition makes the "no" a "yes"), a type E (how the
# trait is written in the question) and a question (which "no" is asked). Used by sweep.jl (a session) and images.jl (package images).
#   D joins by the later definition, M is a member before (where the route allows one), N never joins.
struct Route; name::String; kind::Symbol; pre::Vector{String}; val::String; def::String; es::Vector{String}; end
const PX = ["X", "Union{Nothing,X}"]; const PP = ["P", "P{Int}", "P{<:Real}"]; const PF = ["P", "P{<:C}", "Union{Nothing,P}"]
const ROUTES = [
  Route("direct",          :plain, ["@trait X", "@implement X M"], "%()", "@implement X D", PX),
  Route("abstract",        :plain, ["@trait X", "@implement X M"], "%()", "@implement X AD", PX),
  Route("subtrait",        :plain, ["@trait X", "@trait Y <: X", "@implement Y M"], "%()", "@implement Y D", PX),
  Route("element",         :plain, ["@trait C", "@trait X", "@implement X Vector{T} where {T<:C}", "@implement C M"], "%[]", "@implement C D", PX),
  Route("element-abstract",:plain, ["@trait C", "@trait X", "@implement X Vector{T} where {T<:C}", "@implement C M"], "%[]", "@implement C AD", PX),
  Route("element-subtrait",:plain, ["@trait C", "@trait C2 <: C", "@trait X", "@implement X Vector{T} where {T<:C}", "@implement C2 M"], "%[]", "@implement C2 D", PX),
  Route("family",          :plain, ["@trait C", "@trait X", "@implement C D", "@implement C M"], "%[]", "@implement X Vector{T} where {T<:C}", PX),
  Route("family-any",      :plain, ["@trait X"], "%[]", "@implement X Vector{T} where {T}", PX),
  Route("nested",          :plain, ["@trait B", "@trait C", "@trait X", "@implement C Vector{T} where {T<:B}", "@implement X Vector{T} where {T<:C}", "@implement B M"], "Vector{%}[]", "@implement B D", PX),
  Route("nested-subtrait", :plain, ["@trait B", "@trait C", "@trait X", "@trait Y <: X", "@implement C Vector{T} where {T<:B}", "@implement Y Vector{T} where {T<:C}", "@implement B M"], "Vector{%}[]", "@implement B D", PX),
  Route("direct",          :param, ["@trait P{A}", "@implement P{Int} M"], "%()", "@implement P{Int} D", PP),
  Route("abstract",        :param, ["@trait P{A}", "@implement P{Int} M"], "%()", "@implement P{Int} AD", PP),
  Route("subtrait",        :param, ["@trait P{A}", "@trait Y{A} <: P{A}", "@implement Y{Int} M"], "%()", "@implement Y{Int} D", PP),
  Route("element",         :param, ["@trait C", "@trait P{A}", "@implement P{T} Vector{T} where {T<:C}", "@implement C M"], "%[]", "@implement C D", [PF; "P{D}"]),
  Route("element-abstract",:param, ["@trait C", "@trait P{A}", "@implement P{T} Vector{T} where {T<:C}", "@implement C M"], "%[]", "@implement C AD", PF),
  Route("element-subtrait",:param, ["@trait C", "@trait C2 <: C", "@trait P{A}", "@implement P{T} Vector{T} where {T<:C}", "@implement C2 M"], "%[]", "@implement C2 D", PF),
  Route("family",          :param, ["@trait C", "@trait P{A}", "@implement C D", "@implement C M"], "%[]", "@implement P{T} Vector{T} where {T<:C}", PF),
  Route("nested",          :param, ["@trait B", "@trait C", "@trait P{A}", "@implement C Vector{T} where {T<:B}", "@implement P{T} Vector{T} where {T<:C}", "@implement B M"], "Vector{%}[]", "@implement B D", PF),
  Route("nested-subtrait", :param, ["@trait B", "@trait C", "@trait P{A}", "@trait Y{A} <: P{A}", "@implement C Vector{T} where {T<:B}", "@implement Y{T} Vector{T} where {T<:C}", "@implement B M"], "Vector{%}[]", "@implement B D", PF),
  # a parametric trait whose own parameter is bounded by a trait
  Route("bounded-param",   :param, ["@trait C", "@trait P{A<:C}", "@implement P{T} Vector{T} where {T}", "@implement C M"], "%[]", "@implement C D", ["P", "Union{Nothing,P}"]),
]
# the questions: name, what it defines (E the type), the question of the value v
const QS = [
  ("call",       "g(x::E) = 1", "g(v)"),
  ("fallback",   "g(x::E) = 1; g(x) = 0", "g(v)"),
  ("fallback-ns","g(x::E) = 1; g(@nospecialize(x)) = 0", "g(v)"),
  ("two",        "g(x::E, y::E) = 1; g(x, y) = 0", "g(v, v)"),
  ("vararg",     "g(x::E...) = 1; g(x...) = 0", "g(v, v)"),
  ("diagonal",   "g(x::T, y::T) where {T<:E} = 1; g(x, y) = 0", "g(v, v)"),
  ("keyword",    "g(; x::E) = 1", "g(; x = v)"),
  ("call-vec",   "g(x::Vector{<:E}) = 1; g(x) = 0", "g([v])"),
  ("call-tuple", "g(x::Tuple{E,Int}) = 1; g(x) = 0", "g((v, 1))"),
  ("call-type",  "g(x::Type{<:E}) = 1; g(x) = 0", "g(typeof(v))"),
  ("store",      "", "(a = Vector{E}(undef, 1); a[1] = v; 1)"),
  ("push",       "", "(a = E[]; push!(a, v); 1)"),
  ("literal",    "", "(E[v]; 1)"),
  ("dict",       "", "(d = Dict{Int,E}(); d[1] = v; 1)"),
  ("ref",        "", "(Ref{E}(v); 1)"),
  ("store-vec",  "", "(a = Vector{Vector{<:E}}(undef, 1); a[1] = [v]; 1)"),
  ("store-tuple","", "(a = Vector{Tuple{E,Int}}(undef, 1); a[1] = (v, 1); 1)"),
  ("field",      "struct F; f::E; end", "(F(v); 1)"),
  ("field-inner","struct F; f::E; F(x) = new(x); end", "(F(v); 1)"),
  ("setfield",   "mutable struct F; f::E; F() = new(); end", "(z = F(); z.f = v; 1)"),
  ("bound",      "struct G{T<:E}; f::T; end", "(G(v); 1)"),
  ("bound-type", "struct G{T<:E} end", "(G{typeof(v)}; 1)"),
  ("isa",        "", "v isa E"),
  ("subtype",    "", "typeof(v) <: E"),
  ("isa-vec",    "", "[v] isa Vector{<:E}"),
  ("isa-tuple",  "", "(v, 1) isa Tuple{E,Int}"),
  ("hasmethod",  "g(x::E) = 1", "hasmethod(g, Tuple{typeof(v)})"),
  ("applicable", "g(x::E) = 1", "applicable(g, v)"),
  ("assert",     "", "(v::E; 1)"),
  ("result",     "h(x)::E = x", "(h(v); 1)"),
  ("convert",    "", "(convert(E, v); 1)"),
  ("local",      "", "(let y::E = v; y end; 1)"),
  ("T-T",        "t(::Type{T}, x::T) where T = 1", "t(E, v)"),
  ("T-T-fb",     "t(::Type{T}, x::T) where T = 1; t(a, b) = 0", "t(E, v)"),
  ("T-T-fbns",   "t(::Type{T}, x::T) where T = 1; t(@nospecialize(a), @nospecialize(b)) = 0", "t(E, v)"),
  ("T-S",        "t(::Type{T}, x::S) where {T, S<:T} = 1", "t(E, v)"),
  ("T-S-fb",     "t(::Type{T}, x::S) where {T, S<:T} = 1; t(a, b) = 0", "t(E, v)"),
  ("T-U-fb",     "t(::Type{T}, x::Union{T,Missing}) where T = 1; t(a, b) = 0", "t(E, v)"),
  ("T-tuple",    "t(::Type{T}, x::Tuple{T,Int}) where T = 1", "t(E, (v, 1))"),
  ("T-tuple-fb", "t(::Type{T}, x::Tuple{T,Int}) where T = 1; t(a, b) = 0", "t(E, (v, 1))"),
  ("T-vec",      "t(::Type{T}, x::Vector{<:T}) where T = 1", "t(E, [v])"),
  ("T-vecS-fb",  "t(::Type{T}, x::Vector{S}) where {T, S<:T} = 1; t(a, b) = 0", "t(E, [v])"),
  ("T-type-fb",  "t(::Type{T}, x::Type{<:T}) where T = 1; t(a, b) = 0", "t(E, typeof(v))"),
  ("vecT-T-fb",  "t(a::Vector{T}, x::T) where T = 1; t(a, b) = 0", "t(E[], v)"),
  ("T-Vec-fb",   "t(::Type{Vector{T}}, x::Vector{<:T}) where T = 1; t(a, b) = 0", "t(Vector{E}, [v])"),
  ("kw-T",       "t(::Type{T}; x::T) where T = 1", "t(E; x = v)"),
  ("functor",    "struct Fn{T} end; (::Fn{T})(x::T) where T = 1", "Fn{E}()(v)"),
  ("ctor-T",     "struct W{T}; f::T; W{T}(x::T) where T = new{T}(x); end", "(W{E}(v); 1)"),
  ("ctor-conv",  "struct W{T}; f::T; end", "(W{E}(v); 1)"),
  ("diag-abs",   "g(x::T, y::T) where T = 1; g(x, y) = 0; const H = Ref{E}(); @noinline seth(@nospecialize(x)) = (try; H[] = x; catch; end; nothing)", "(Base.invokelatest(seth, v); g(H[], v))"),
  ("bnd-T", "struct G{T<:E}; x::Int; end; t(::Type{T}, y::G{T}) where T = 1; const HG = Ref{Any}(nothing); @noinline setg(@nospecialize(x)) = (HG[] = try; G{x}(1); catch; nothing; end; nothing)", "(Base.invokelatest(setg, typeof(v)); t(typeof(v), HG[]::G))"),
  ("bnd-T-fb", "struct G{T<:E}; x::Int; end; t(::Type{T}, y::G{T}) where T = 1; t(a, b) = 0; const HG = Ref{Any}(nothing); @noinline setg(@nospecialize(x)) = (HG[] = try; G{x}(1); catch; nothing; end; nothing)", "(Base.invokelatest(setg, typeof(v)); t(typeof(v), HG[]::G))"),
  ("bnd-val-fb", "struct G{T<:E}; x::Int; end; t(y::T, z::G{T}) where T = 1; t(a, b) = 0; const HG = Ref{Any}(nothing); @noinline setg(@nospecialize(x)) = (HG[] = try; G{x}(1); catch; nothing; end; nothing)", "(Base.invokelatest(setg, typeof(v)); t(v, HG[]::G))"),
  ("bnd-abs-fb", "abstract type AG{T<:E} end; struct G{T<:E} <: AG{T}; x::Int; end; t(::Type{T}, y::AG{T}) where T = 1; t(a, b) = 0; const HG = Ref{Any}(nothing); @noinline setg(@nospecialize(x)) = (HG[] = try; G{x}(1); catch; nothing; end; nothing)", "(Base.invokelatest(setg, typeof(v)); t(typeof(v), HG[]::AG))"),
  ("bnd-tuple", "struct G{T<:E}; x::Int; end; t(z::Tuple{T,G{T}}) where T = 1; const HG = Ref{Any}(nothing); @noinline setg(@nospecialize(x)) = (HG[] = try; G{x}(1); catch; nothing; end; nothing)", "(Base.invokelatest(setg, typeof(v)); t((v, HG[]::G)))"),
  ("bnd-union-fb", "struct G{T<:E}; x::Int; end; t(::Type{T}, y::Union{Nothing,G{T}}) where T = 1; t(a, b) = 0; const HG = Ref{Any}(nothing); @noinline setg(@nospecialize(x)) = (HG[] = try; G{x}(1); catch; nothing; end; nothing)", "(Base.invokelatest(setg, typeof(v)); t(typeof(v), HG[]::G))"),
  ("sup-fb", "abstract type AG{T} end; struct G{T<:E} <: AG{T}; x::Int; end; t(::AG{D}) = 1; t(::AG{AD}) = 1; t(::AG{Vector{D}}) = 1; t(::AG{Vector{Vector{D}}}) = 1; t(a) = 0; const HG = Ref{Any}(nothing); @noinline setg(@nospecialize(x)) = (HG[] = try; G{x}(1); catch; nothing; end; nothing)", "(Base.invokelatest(setg, typeof(v)); t(HG[]::G))"),
  ("sup-T-fb", "abstract type AG{T} end; struct G{T<:E} <: AG{T}; x::Int; end; t(::Type{T}, ::AG{T}) where T = 1; t(a, b) = 0; const HG = Ref{Any}(nothing); @noinline setg(@nospecialize(x)) = (HG[] = try; G{x}(1); catch; nothing; end; nothing)", "(Base.invokelatest(setg, typeof(v)); t(typeof(v), HG[]::G))"),
  ("sup-T", "abstract type AG{T} end; struct G{T<:E} <: AG{T}; x::Int; end; t(::AG{T}, ::Vector{T}) where T = 1; const HG = Ref{Any}(nothing); @noinline setg(@nospecialize(x)) = (HG[] = try; G{x}(1); catch; nothing; end; nothing)", "(Base.invokelatest(setg, typeof(v)); t(HG[]::G, [v]))"),
  ("vec-vec-fb", "t(::Vector{T}, ::Vector{T}) where T = 1; t(a, b) = 0; const HV = Ref{Any}(nothing); @noinline setg(@nospecialize(x)) = (HV[] = x; nothing)", "(Base.invokelatest(setg, [v]); t(HV[]::Vector{<:E}, [v]))"),
  ("absvec-fb", "t(::AbstractVector{T}, ::Type{T}) where T = 1; t(a, b) = 0; const HV = Ref{Any}(nothing); @noinline setg(@nospecialize(x)) = (HV[] = x; nothing)", "(Base.invokelatest(setg, [v]); t(HV[]::Vector{<:E}, typeof(v)))"),
  ("twice", "g(x::E) = 1; g(x::E) = 2", "g(v)"),
  ("twice-type", "g(x::Type{<:E}) = 1; g(x::Type{<:E}) = 2", "g(typeof(v))"),
  ("twice-T", "t(::Type{T}, x::T) where T = 1; t(::Type{T}, x::T) where T = 2", "t(E, v)"),
  ("hasm-T",     "t(::Type{T}, x::T) where T = 1", "hasmethod(t, Tuple{Type{E}, typeof(v)})"),
  ("appl-T",     "t(::Type{T}, x::T) where T = 1", "applicable(t, E, v)"),
]
# a method added: the "no" is a call without a method, the later definition a method; no trait, a trait's method, a conversion
const METHODS = [
  ("method",          ["@trait X"], "%()", "", "g(v)", "function g end", "g(x::D) = 1"),
  ("method-fb",       ["@trait X"], "%()", "", "g(v)", "g(x) = 0", "g(x::D) = 1"),
  ("method-at-trait", ["@trait X", "@implement X D", "@implement X M"], "%()", "", "g(v)", "g(x) = 0", "g(x::X) = 1"),
  ("method-at-trait-none", ["@trait X", "@implement X D"], "%()", "", "g(v)", "function g end", "g(x::X) = 1"),
  ("convert-method",  ["@trait X", "@implement X M"], "%()", "", "(a = Vector{X}(undef, 1); a[1] = v; 1)", "", "Base.convert(::Type{X}, x::D) = M()"),
  ("convert-method-P",["@trait P{A}", "@implement P{Int} M"], "%()", "", "(a = Vector{P}(undef, 1); a[1] = v; 1)", "", "Base.convert(::Type{P}, x::D) = M()"),
  ("method-T",        ["@trait X", "@implement X D"], "%()", "", "t(X, v)", "t(a, b) = 0", "t(::Type{T}, x::T) where T = 1"),
  ("method-T-P",      ["@trait P{A}", "@implement P{Int} D"], "%()", "", "t(P, v)", "t(a, b) = 0", "t(::Type{T}, x::T) where T = 1"),
]
struct Case; name::String; pre::Vector{String}; val::String; def::String; body::String; end
subE(s, E) = replace(s, r"\bE\b" => E)
function allcases()
    cs = Case[]
    for r in ROUTES, E in r.es, (q, d, b) in QS
        push!(cs, Case("$(r.kind) $(r.name) | $E | $q", [r.pre; isempty(d) ? String[] : [subE(d, E)]], r.val, r.def, subE(b, E)))
    end
    for (n, pre, val, _, b, d, def) in METHODS
        push!(cs, Case("$n | - | method", [pre; isempty(d) ? String[] : [d]], val, def, b))
    end
    cs
end
const TYPES = "abstract type AD end; struct D <: AD end; struct M end; struct N end"
# the module's text: types, declarations, the values, the callers. Modes: const (the value a constant), arg (an argument), any
# (from a Ref{Any}), union (from a Ref of the three types), late (compiled only after). `any` and `arg` are asked at M and N too.
value(c, T) = replace(c.val, "%" => T)
function callers(c)
    v(T) = value(c, T)
    """
    const vD = $(v("D")); const vM = $(v("M")); const vN = $(v("N"))
    q_const() = (v = vD; $(c.body))
    q_arg(v) = $(c.body)
    q_any(r::Ref{Any}) = (v = r[]; $(c.body))
    q_union(r::Ref{Union{typeof(vD),typeof(vM),typeof(vN)}}) = (v = r[]; $(c.body))
    q_late(v) = $(c.body)
    const U = Union{typeof(vD),typeof(vM),typeof(vN)}
    ask(f, a...) = try string(Base.invokelatest(f, a...)) catch e; (while e isa LoadError; e = e.error; end; string(nameof(typeof(e)))) end
    """
end
const OLDASKS = ["const" => "ask(q_const)", "arg D" => "ask(q_arg, vD)", "arg M" => "ask(q_arg, vM)", "arg N" => "ask(q_arg, vN)", "any D" => "ask(q_any, Ref{Any}(vD))",
    "any M" => "ask(q_any, Ref{Any}(vM))", "any N" => "ask(q_any, Ref{Any}(vN))", "union D" => "ask(q_union, Ref{U}(vD))", "union M" => "ask(q_union, Ref{U}(vM))", "union N" => "ask(q_union, Ref{U}(vN))"]
const NEWASKS = ["late D" => "ask(q_late, vD)", "late N" => "ask(q_late, vN)", "new D" => "ask(eval(:(v -> \$(Meta.parse(BODY)))), vD)", "new N" => "ask(eval(:(v -> \$(Meta.parse(BODY)))), vN)"]
