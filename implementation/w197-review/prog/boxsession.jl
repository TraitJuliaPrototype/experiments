# w197-review: in a session, the two ways the build probes showed a member that fails its check go unchecked: an
# operation's call at a box of a trait that does not erase by default (box.jl), and at a value typed by its trait read
# from a field (split.jl). Which method runs, whether the member is checked, what the call returns.
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
struct Place; g::Grow; end
say(xs...) = println("boxsession: ", xs...)
say("methods of gsz: ", join(string.(methods(gsz)), " | "))
d = Dynamic{Grow}(FW(3))
say("Dynamic{Grow}(FW(3)) made: ", typeof(d))
say("which(gsz, (Dynamic{Grow},)): ", which(gsz, (Dynamic{Grow},)))
f(d) = gsz(d)
say("gsz(d) through a function: ", try repr(f(d)) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 200) end)
say("code_typed of f(::Dynamic{Grow}): ", first(replace(string(code_typed(f, (Dynamic{Grow},))[1]), '\n' => ' '), 600))
g(p) = gsz(p.g)
p = Place(FW(3))
say("gsz(p.g) through a function: ", try repr(g(p)) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 200) end)
say("code_typed of g(::Place): ", first(replace(string(code_typed(g, (Place,))[1]), '\n' => ' '), 900))
say("the library's answer at FW{Int64}: ", let r = get(TraitWorld._CHECKED, (FW{Int64}, Grow), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end)
h(x::Grow) = gsz(x)
say("h(FW(3)), a method at the set: ", try repr(h(FW(3))) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 200) end)
