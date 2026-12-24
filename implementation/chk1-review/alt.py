# chk1-review: the two stricter rules for Julia's code read, as edits of the stage's bounds.jl.    alt.py <one or more, with +> <src/bounds.jl>
# bound: a call in Julia's code read that some type under the bound has no method for is a fault (a raise, a dispatch, an identity test stay Julia's).
# answers: in a frame of Julia's that was given the module's code, a call at a union of types, one of which it has no method for, and an
#          assertion that some type of the value breaks, are the module's (what the code it gave answers is not Julia's own).
# asserts: with `answers`: the assertion whatever the value's type (an unknown one too), and `ifelse` at a condition that may be no Bool.
# egal:    `x === c` is not answered where the type of `c` itself holds a stand-in (finding 656's repair).
# trust:   a declaration of a package whose check failed settles nothing; of a package never checked, it is a residual (636).
# names:   in the module's own code, `setproperty!(r, s, v)` at a name that is no constant is a fault where some field cannot take `v`; a call
#          inferred at its constants is judged there alone, a recursion at the types (637).
# conc:    at concrete types, a function of the module that is no entry and whose answer is a union, run by Julia's code, is "not yet" as before
#          the stage (what Julia's code does with the answer is not known): declare its result, or write the loop (655's half at concrete types).
# handed:  an assumption of a call that is given code keeps the fault that nobody read what runs it (658).
import sys
which, p = sys.argv[1:]
which = which.split("+")
s = open(p).read()
def sub(a, b, n=1):
    global s
    assert s.count(a) >= 1, a
    s = s.replace(a, b) if n == 0 else s.replace(a, b, n)
if "bound" in which:
    sub("    if quiet\n        # (what it raises", "    if quiet && !(G isa Vector && !covers_bound(G))\n        # (what it raises")
    sub("G isa Vector && !covers_bound(G) && !quiet &&", "G isa Vector && !covers_bound(G) &&")
    sub("ms isa Vector && !covers_bound(ms) && !quiet &&", "ms isa Vector && !covers_bound(ms) &&")
    sub('quiet || fault!(st, sv, :nomethod, fm, Msg("no method: ", atype))', 'fault!(st, sv, :nomethod, fm, Msg("no method: ", atype))')
if "answers" in which:
    # the split rule and the raise rule hold in such a frame
    sub("    julia_frame(st, sv) && return nothing           # (a raise in Julia's code read is Julia's)", "    julia_frame(st, sv) && !answers(st, sv, atype) && return nothing")
    sub("    julia_frame(st, sv) && return nothing\n    ss = splits_of(sig)", "    julia_frame(st, sv) && !answers(st, sv, atype) && return nothing\n    ss = splits_of(sig)")
    sub("function julias_own(st::State", "answers(st::State, sv, @nospecialize(atype)) = !isempty(frame_given(st, sv)) && (u = Base.unwrap_unionall(atype); u isa DataType && any(p -> p isa Union, u.parameters))\nfunction julias_own(st::State")
    sub("    isempty(gs) && return true\n", "    isempty(gs) && return true\n    any(a -> !(a isa Core.TypeofVararg) && widenconst(a) isa Union, argtypes[2:end]) && return false\n")
    sub("    julia_frame(st, sv) && store_escapes!(st, sv, f, argtypes[2:end])\n",
        "    julia_frame(st, sv) && store_escapes!(st, sv, f, argtypes[2:end])\n"
        "    if f === typeassert && length(argtypes) == 3 && argtypes[3] isa Const && argtypes[3].val isa Type && widenconst(argtypes[2]) isa Union && julia_frame(st, sv) && !isempty(frame_given(st, sv)) &&\n"
        "       !holds_standin(st, argtypes[3].val) && !ask_below(st, first(generalize(st, widenconst(argtypes[2]))), argtypes[3].val)\n"
        "        st.sv = sv\n        fault!(st, sv, :result, Core, Msg(\"Julia's code asserts a \", argtypes[3].val, \" of an answer of code given to it, which is \", widenconst(argtypes[2])))\n    end\n")
if "egal" in which:
    sub("    c === nothing && return Bool\n    g = gen_of", "    (c === nothing || holds_standin(st, typeof(c.val))) && return Bool\n    g = gen_of")
    sub("    singleton_const(c) ? test_branch", "    singleton_const(c) && !holds_standin(st, typeof(c.val)) ? test_branch")
if "trust" in which:
    sub("        ask_declared!(st, kft, atype)\n", """        ask_declared!(st, kft, atype)
        if fm isa Module && !is_julias(fm) && !within(fm, TW) && !within(fm, st.root)
            P = TW._package_root(fm)
            asked!(st, :passed, P)
            t = get(PASSED, P, nothing)
            t === false && fault!(st, sv, :obligation, fm, Msg("a declaration of a package whose check refused it: ", atype))
            t === nothing && fault!(st, sv, :residual, fm, Msg("rests on a declaration nobody checked: ", atype); residual = true)
        end
""")
if "names" in which:
    sub("    # a function given to a box of a `Callable`\n    boxed", """    if own_frame(st, sv) && kft === typeof(setproperty!) && length(argtypes) == 4 && !(argtypes[3] isa Const) && widenconst(argtypes[3]) === Symbol
        R, V = widenconst(argtypes[2]), widenconst(argtypes[4])
        if R isa DataType && isconcretetype(R) && !isstandin(st, R)
            gV = first(generalize(st, V))
            bad = any(F -> !ask_below(st, V, F) && !(isconcretetype(F) && isconcretetype(V) && !isempty(Base._methods_by_ftype(Tuple{typeof(convert), Type{F}, V}, -1, st.world)) &&
                      Base.infer_return_type(convert, (Type{F}, V)) !== Union{}), fieldtypes(R))
            bad && fault!(st, sv, :name, fm, Msg("a field's setting at a name no constant decides, whose value some field cannot take: ", atype))
        end
    end
    # a function given to a box of a `Callable`
    boxed""")
    sub("    e isa Core.CodeInstance && is_julias((CC.get_ci_mi(e).def::Method).module) || return false\n", "    e isa Core.CodeInstance || return false\n")
if "conc" in which:
    sub("    for r in rs, mi in r.insts\n        m = mi.def::Method\n", "    ans = IdDict{Method,Any}()          # what each of the module's non-entries answers, at all the types it is run at\n    for r in rs, mi in r.insts\n        m = mi.def::Method\n")
    sub("        !open && within(m.module, st.root) && !of_library(m) && !read_here(st, m) && read_own!(st, sv, mi) && continue\n",
        """        if !open && within(m.module, st.root) && !of_library(m) && !read_here(st, m) && read_own!(st, sv, mi)
            a = owned_ci(mi, nothing)
            a === nothing || (ans[m] = Union{get(ans, m, Union{}), widenconst(a.rettype)})
            continue
        end
""")
    sub("    # (a method already at fault says why; what else the call may run is not asked beside it)\n",
        """    for (m, t) in ans
        t isa Union && fault!(st, sv, :notyet, fm, Msg("not yet: Julia's ", kft, " is given ", m.sig, ", whose answer is one of several types, ", t, ": ", atype))
    end
    # (a method already at fault says why; what else the call may run is not asked beside it)
""")
if "handed" in which:
    sub("const ASSUMED_KINDS = (:nomethod, :openvalue, :generated)", "const ASSUMED_KINDS = (:nomethod,)")
if "asserts" in which:
    a = "f === typeassert && length(argtypes) == 3 && argtypes[3] isa Const && argtypes[3].val isa Type && widenconst(argtypes[2]) isa Union && julia_frame"
    sub(a, a.replace("widenconst(argtypes[2]) isa Union && ", ""))
    sub("    julia_frame(st, sv) && store_escapes!(st, sv, f, argtypes[2:end])\n",
        "    julia_frame(st, sv) && store_escapes!(st, sv, f, argtypes[2:end])\n"
        "    if f === ifelse && length(argtypes) == 4 && julia_frame(st, sv) && !isempty(frame_given(st, sv)) && !(widenconst(argtypes[2]) <: Bool)\n"
        "        st.sv = sv\n        fault!(st, sv, :branch, Core, Msg(\"Julia's code chooses by an answer that is \", widenconst(argtypes[2])))\n    end\n")
open(p, "w").write(s)
