# chk4: the repairs broken on purpose: name, the text replaced in src/bounds.jl, by what, the corpus rows (CF…) of which one at least must fail.
import sys
M = [
 ("effect-any-result", "            sig[2] === Nothing || ask_below(st, t, sig[2]) || fault!(", "            true || ask_below(st, t, sig[2]) || fault!(", "3"),
 ("effect-none", "            sig[2] === Nothing || ask_below(st, t, sig[2]) || fault!(", "            ask_below(st, t, sig[2]) || fault!(", "1 2"),
 ("ctor-unread", "&& all(mm -> implicit_ctor((mm::Core.MethodMatch).method), ms)\n            row!", "&& false\n            row!", "5 6"),
 ("ctor-unasked", "            settles!(interp, st, sv, fm, atype)\n            q = Any[fm, atype] ", "            return done(first(julia_rtx(st, atype, max_methods)))\n            q = Any[fm, atype] ", "7"),
 ("field-mutable", "    (i === nothing || (f === getproperty && !reads_field(st, T))) && return nothing\n    return CC.MustAlias(o, v, i, ft)", "    i = Base.fieldindex(T, name)\n    return CC.MustAlias(o, v, i, ft)", "11"),
 ("field-of-another-value", "        j > x.id && return nothing\n", "", "12"),
 ("told-none", "    return slot === nothing || t === e ? rt : tested(slot, t, e)", "    return rt", "13"),
 ("one-type-none", "        r = one_type_each!(st, sub, ps, m)\n", "        r = false\n", "14 16"),
 ("one-type-any", "        r = one_type_each!(st, sub, ps, m)\n", "        r = nothing\n", "26"),
 ("keyword-cut", "            w = TypeVar(T.var.name, _gen(st, T.var.ub, vars, depth + 1))\n", "            return _cutvar(vars)\n            w = T.var\n", "17"),
 ("ctor-not-called", "            m isa Method && !is_julias(m.module) && push!(called, callee_type(mi.specTypes)) ", "            false && push!(called, callee_type(mi.specTypes)) ", "m36"),
 ("answer-tested", "quiet && !at_answer(st, sv, arginfo.fargs) ? lack!", "quiet ? lack!", "25"),
 ("wrapper-closed-none", "        T === t && return call\n        for v in reverse!(vs)", "        return call\n        for v in reverse!(vs)", "22 24"),
 ("wrapper-unopened", "        opened = open_wrappers(st, arginfo.argtypes, atype)\n", "        opened = nothing\n", "20"),
 ("wrapper-any", "        X = wrapped_bound(widenconst(a))\n        X === nothing && continue\n", "        X = wrapped_bound(widenconst(a))\n        X === nothing && continue\n        X = Any\n", "20"),
]
if sys.argv[1] == 'list': print('\n'.join(m[0] for m in M)); sys.exit()
m = next(m for m in M if m[0] == sys.argv[1]); s = open(sys.argv[2]).read()
if s.count(m[1]) != 1: print(s.count(m[1]), 'places', file=sys.stderr); sys.exit(1)
open(sys.argv[2], 'w').write(s.replace(m[1], m[2])); print(' '.join(f'cf{int(r):02d}' if r.isdigit() else r for r in m[3].split()))
