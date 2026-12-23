# ne8b-review (E-767): how far finding 420 reaches: a module whose entry asks about an open set at a value of a known struct
# around an open value, checked while the struct is no member; then one instance, `Wr{Int}`, joins the set: the
# entry is checked again and runs. A pass there and a run that breaks the declared `::Int` is a wrong acceptance.      SETTING=on;  one case a process: <case>
using TraitWorld
const IMPL = "Base.:(==)(a::Wr{Int}, b::Wr{Int})::Bool = true; Base.hash(a::Wr{Int}, h::UInt)::UInt = h; @implement Base.Equatable Wr{Int}"
const CS = [
 "isa" => ("", "x isa Base.Equatable ? \"s\" : 1"),
 "isaunion" => ("", "x isa Union{Nothing,Base.Equatable} ? \"s\" : 1"),
 "isatuple" => ("", "(x,) isa Tuple{Base.Equatable} ? \"s\" : 1"),
 "isavector" => ("", "[x] isa Vector{<:Base.Equatable} ? \"s\" : 1"),
 "isaneg" => ("", "!(x isa Base.Equatable) ? 1 : \"s\""),
 "typeassert" => ("", "try; x::Base.Equatable; \"s\"; catch; 1; end"),
 "subtype" => ("", "typeof(x) <: Base.Equatable ? \"s\" : 1"),
 "subtypeT" => ("", "Wr{T} <: Base.Equatable ? \"s\" : 1"),
 "isatype" => ("", "Wr{T} isa Type{<:Base.Equatable} ? \"s\" : 1"),
 "intersect" => ("", "typeintersect(Wr{T}, Base.Equatable) === Union{} ? 1 : \"s\""),
 "applicable" => ("ap(x::Base.Equatable) = 1", "applicable(ap, x) ? \"s\" : 1"),
 "bound" => ("h(x) = 1\nh(x::Base.Equatable) = \"s\"", "h(x)"),
 "boundT" => ("h(x) = 1\nh(x::S) where {S<:Base.Equatable} = \"s\"", "h(x)"),
 "boundvec" => ("h(x) = 1\nh(x::Vector{<:Base.Equatable}) = \"s\"", "h([x])"),
 "splat" => ("h(x...) = 1\nh(x::Base.Equatable...) = \"s\"", "h(x, x)"),
 "invoke" => ("h(x) = 1\nh(x::Base.Equatable) = \"s\"", "invoke(h, Tuple{Any}, x)"),
 "field" => ("struct Bx; v::Base.Equatable; end", "try; Bx(x); \"s\"; catch; 1; end"),
 "new" => ("struct Bx; v::Base.Equatable; Bx(x::Wr) = new(x); end", "try; Bx(x); \"s\"; catch; 1; end"),
 "apply" => ("struct Fo{S<:Base.Equatable} end", "try; Fo{Wr{T}}; \"s\"; catch; 1; end"),
 "isaown" => ("tst(y) = y isa Base.Equatable", "tst(x) ? \"s\" : 1"),
]
one(e) = (e isa LoadError && (e = e.error); first(replace(sprint(showerror, e), r"\s+" => " "), 330))
function run1(n, k, sig, pre, ex, arg)
    m = "R$(n)_$k"
    ok = try include_string(Main, "module $m\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport e\nstruct Wr{T}; x::T; end\n$pre\nfunction e($sig)::Int where {T<:Base.Equatable}\n return $ex\nend\nend"); true catch e; println(rpad("$n $k", 22), " REFUSED  ", one(e)); false end
    ok || return
    M = getglobal(Main, Symbol(m)); call() = try repr(Base.invokelatest(M.e, Base.invokelatest(arg, M))) catch e; "raises " * first(one(e), 70) end
    a = call(); j = try include_string(M, IMPL); "" catch e; " (implement: " * one(e) * ")" end
    r = Base.invokelatest(check_bounds, M; ms = collect(methods(M.e))); v = only(r.verdicts).verdict
    b = call(); println(rpad("$n $k", 22), " accepted  before: ", a, "  after: checked again ", v, ", run ", b, j, v === :pass && startswith(b, "raises") ? "   WRONG ACCEPTANCE" : "")
end
k = ARGS[1]; pre, ex = Dict(CS)[k]
Base.invokelatest(run1, "wr", k, "x::Wr{T}", pre, ex, M -> M.Wr(1)); flush(stdout)
Base.invokelatest(run1, "union", k, "x::Union{Wr{T},Nothing}", pre, ex, M -> M.Wr(1)); flush(stdout)
