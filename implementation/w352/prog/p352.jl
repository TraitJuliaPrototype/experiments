# w352 (finding 352): code compiled in the compile whose queue fails a member, and whether it runs. Each way in a process of
# its own (`julia --project=<TraitWorld> p352.jl <way>`), its statements at top level as in the REPL. `FW{P}` is a member
# of `Grow` whose `gsz` returns 1.5 where `::Int` is declared (its check fails); `GW{P}` a member that passes. The rule
# (compiler §10.4): a member whose check fails is never used through the trait; its use raises its ImplementError, in the
# statement that compiled it and in every later one.
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
struct GW{P}; x::P; end
gsz(w::GW) = 2
@implement Grow GW{P} where {P}
nsp(@nospecialize(x::Grow)) = gsz(x)
nspf(n) = nsp(FW(n))
nspg(n) = nsp(GW(n))
nsf(x::Grow) = gsz(x)                        # a specialized method at the set
nsff(n) = nsf(FW(n))
run1(f, x) = try repr(f(x)) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 60) end
function func()                             # the review's case: a loop, then the first use
    for i in 1:1; end
    return run1(nspf, 3)
end
function funcg()                            # the same at the passing member
    for i in 1:1; end
    return run1(nspg, 3)
end
function funcs()                            # the same at a specialized method
    for i in 1:1; end
    return run1(nsff, 3)
end
unboxed(n) = nsp(FW(n)) + 1                 # a caller that takes nsp's result as inferred (Int64)
function funcu()
    for i in 1:1; end
    return run1(unboxed, 3)
end
constf() = nspf(3)                          # a caller whose result inference folds (no try): 1.5 is a constant to it
constg() = constf()                         # and its caller
function func2()                           # dbg/thunk.jl's func2: the loop, then the use, with no try
    for i in 1:1; end
    return nspf(3)
end
tryc(f) = try repr(f()) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 60) end
answer() = let r = get(TraitWorld._CHECKED, (FW{Int64}, Grow), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end
say(xs...) = println("p352: ", xs...)
const way = Symbol(ARGS[1])
# A top-level block with a loop is compiled as a thunk and inferred before it runs; one with no loop is interpreted.
if way === :thunk                           # the first use inside a compiled top-level block
    for i in 1:1; end
    say("thunk: ", run1(nspf, 3), "; again ", run1(nspf, 3), "; FW at Grow ", answer())
elseif way === :thunkfunc                   # the review's dbg/thunk.jl `func`: a function called from a compiled block
    for i in 1:1; end
    say("thunkfunc: ", func(), "; again ", func(), "; FW at Grow ", answer())
elseif way === :thunkspec                   # the same at a specialized method of the set
    for i in 1:1; end
    say("thunkspec: ", funcs(), "; again ", funcs(), "; FW at Grow ", answer())
elseif way === :thunkunboxed                # a caller compiled to take the result unboxed
    for i in 1:1; end
    say("thunkunboxed: ", funcu(), "; again ", funcu(), "; FW at Grow ", answer())
elseif way === :thunkctl                    # the control: the member passes
    for i in 1:1; end
    say("thunkctl: ", funcg(), "; again ", funcg(), "; GW passes")
elseif way === :thunkconst                  # a folded result in a compiled block: the block holds the constant
    for i in 1:1; end
    r1 = try constg() catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 60) end
    r2 = try constg() catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 60) end
    say("thunkconst: ", r1, "; again ", r2, "; FW at Grow ", answer())
elseif way === :thunkfunc2                  # dbg/thunk.jl's func2 in a compiled block: an uncaught raise ends the process
    for i in 1:1; end
    say("thunkfunc2: ", func2(), "; again ", func2(), "; FW at Grow ", answer())
elseif way === :second                      # a second statement after the compiled block's first use
    for i in 1:1; end
    say("second: first statement ", func(), "; FW at Grow ", answer())
end
way === :second && say("second: second statement (interpreted) ", func(), "; dynamic ", Base.invokelatest(func))
if way === :second
    for i in 1:1; end
    say("second: third statement (compiled) ", func(), "; nspf ", run1(nspf, 3))
end
way === :direct && say("direct: ", func(), "; again ", func(), "; FW at Grow ", answer())   # a function compiled by a direct call from an interpreted statement
way === :latest && say("latest: ", Base.invokelatest(func), "; again ", Base.invokelatest(func), "; FW at Grow ", answer())
way === :directconst && say("directconst: ", tryc(constg), "; again ", tryc(constg), "; FW at Grow ", answer())   # the folded result, compiled by dispatch
way === :directctl && say("directctl: ", funcg(), "; again ", funcg())
