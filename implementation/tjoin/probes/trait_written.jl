# Finding 1200: the forms whose types name the trait X the user wrote, with D, E under X by definition and S by `@implement`.
#     julia [--project=<TraitWorld>] trait_written.jl <mode>
# modes: unrelated   v1.13.2, S no subtype of X: the same types with no membership
#        under       v1.13.2, `struct S <: X`: an abstract type in the trait's place
#        trait       this build, `@implement X S`
#        proposal    this build, and in this session only: a join that is `Any` answers X where one of the two types is the trait X and the other is in it
const mode = ARGS[1]
# (the definitions from a string: a macro in an `if` at top level expands before the library is loaded)
include_string(Main, mode in ("unrelated", "under") ? """
    abstract type X end; abstract type Y <: X end
    struct D <: X end; struct E <: X end; struct F <: Y end
    struct S $(mode == "under" ? "<: X" : "") end
    istr(T) = false
    """ : """
    using TraitWorld
    @trait X begin; end
    @trait Y <: X begin; end
    struct S end;      @implement X S
    struct D <: X end; @implement X D
    struct E <: X end; @implement X E
    struct F <: Y end; @implement Y F; @implement X F
    struct G end
    istr(T) = TraitWorld.istrait(T)
    """)
if mode == "proposal"
    const W0 = Base.get_world_counter()
    @eval Base function typejoin(@nospecialize(a), @nospecialize(b))
        r = Core.invoke_in_world($W0, typejoin, a, b)
        r === Any && a isa Type && b isa Type || return r
        return $istr(b) && a <: b ? b : $istr(a) && b <: a ? a : r
    end
end
row(w, f) = println(rpad(w, 50), " => ", try; f(); catch e; "raises " * first(split(sprint(showerror, e), '\n')); end)
short(x) = replace(string(x), "Main." => "")
xs = X[D(), E()]; h(::Vector{<:X}) = "yes"; h(_) = "no"
function main()
    row("1. typejoin(X, S), typejoin(S, X)", () -> short((typejoin(X, S), typejoin(S, X))))
    row("2. typejoin(D, S), typejoin(D, E)", () -> short((typejoin(D, S), typejoin(D, E))))
    row("3. vcat(X[D(), E()], [S()])", () -> short(typeof(vcat(xs, [S()]))))
    row("4. [xs; S()]", () -> short(typeof([xs; S()])))
    row("5. union(xs, [S()])", () -> short(typeof(union(xs, [S()]))))
    row("6. replace(xs, D() => S())", () -> short(typeof(replace(xs, D() => S()))))
    row("7. merge(Dict{Int,X}(..), Dict(2 => S()))", () -> short(typeof(merge(Dict{Int,X}(1 => D()), Dict(2 => S())))))
    row("8. promote_type(X, S)", () -> short(promote_type(X, S)))
    row("9. map(identity, X[S(), D()])", () -> short(typeof(map(identity, X[S(), D()]))))
    row("10. [x for x in X[S(), D()]]", () -> short(typeof([x for x in X[S(), D()]])))
    row("11. identity.(X[S(), D()])", () -> short(typeof(identity.(X[S(), D()]))))
    row("12. [S(), D()]", () -> short(typeof([S(), D()])))
    row("13. [F(), D()], Y <: X", () -> short(typeof([F(), D()])))
    row("14. a method at Vector{<:X} takes 3, 9, 12", () -> (h(vcat(xs, [S()])), h(map(identity, X[S(), D()])), h([S(), D()])))
    # does the order of three matter?
    row("15. vcat(xs, [S()], [D()])", () -> short(typeof(vcat(xs, [S()], [D()]))))
    row("16. vcat([S()], [D()], xs)", () -> short(typeof(vcat([S()], [D()], xs))))
    row("17. typejoin(typejoin(X, S), D), (X, (S, D))", () -> short((typejoin(typejoin(X, S), D), typejoin(X, typejoin(S, D)))))
end
Base.invokelatest(main)
if mode in ("trait", "proposal")       # does a join change with the memberships in force? G is a type of its own, which a third party makes a member
    Base.invokelatest(() -> row("18. vcat(xs, [G()]), G no member", () -> short(typeof(vcat(xs, [G()])))))
    include_string(Main, "@implement X G")
    Base.invokelatest(() -> row("19. the same, after @implement X G", () -> short(typeof(vcat(xs, [G()])))))
    Base.invokelatest(getglobal(Main, :delete_membership), X, G)
    Base.invokelatest(() -> row("20. the same, after delete_membership(X, G)", () -> short(typeof(vcat(xs, [G()])))))
end
