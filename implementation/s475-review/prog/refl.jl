# insertion, reflection and deletion with two methods that are equal through a membership; traits that join at lower bounds
using TraitWorld, Test
@trait Q; @trait R; @trait X; struct EM end; @implement Q EM; struct GW end; @implement Q GW; struct BV end; @implement X BV; @implement R BV
sg(m) = replace(string(m.sig), r"typeof\([^)]*\)" => "f", "Main." => "")
p(n, x...) = (println(rpad(n, 32), join(x, "  ")); flush(stdout)); w(f, a...) = try Base.invokelatest(f, a...) catch e; e isa MethodError ? (occursin("ambiguous", sprint(showerror, e)) ? :A : :M) : e end
f(::Union{Q,EM}) = 1; f(::Q) = 2
p("two methods", length(methods(f)), sg(which(f, (EM,))), sg(which(f, (GW,))), sg.(collect(methods(f, (EM,)))))
p("ambiguities", length(Test.detect_ambiguities(Main)), length(methods(f)) < 2 || Base.isambiguous(methods(f)[1], methods(f)[2]))
f(::Q) = 3; p("again: same count", length(methods(f)), w(f, EM()), w(f, GW()))
Base.delete_method(which(f, (EM,))); p("the narrower deleted", length(methods(f)), w(f, EM()), w(f, GW()))
f(::Q) = 4; p("defined again", length(methods(f)), w(f, EM()), w(f, GW()))
Base.delete_method(only(m for m in methods(f) if occursin("Union", sg(m)))); p("the wider deleted", length(methods(f)), w(f, EM()), w(f, GW()))
f(::Union{Q,EM}) = 5; delete_membership(Q, EM); p("the membership ended", length(methods(f)), w(f, EM()), w(f, GW())); @implement Q EM; p("and back", w(f, EM()), w(f, GW()))
module MO; import ..f, ..Q, ..EM; f(::Union{Q,EM}) = 6; f(::Q) = 7; end; p("from another module", length(methods(f)), w(f, EM()), string(parentmodule(which(f, (EM,)))))
# (Union{Q,EM} and Union{EM,Q} are one type; an alias, a variable)
g(::Union{Q,EM}) = 1; g(::Union{EM,Q}) = 2; g(x::T) where {T<:Union{Q,EM}} = 3; p("the same as written", length(methods(g)), w(g, EM()))
g(::Q) = 4; g(x::T) where {T<:Q} = 5; p("a variable for the type", length(methods(g)), w(g, EM()))
# keywords
k(::Union{Q,EM}; a = 1) = (1, a); k(::Q; a = 1) = (2, a); p("keywords", w(() -> k(EM(); a = 5)), w(() -> k(EM())), w(() -> k(GW(); a = 3)))
Base.delete_method(which(k, (EM,))); p("keywords, one deleted", w(() -> k(EM(); a = 5)), w(() -> k(EM())))
# invoke
p("invoke", invoke(f, Tuple{Union{Q,EM}}, EM()), invoke(f, Tuple{Q}, EM()))
