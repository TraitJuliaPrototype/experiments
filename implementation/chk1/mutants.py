# chk1: the repairs broken on purpose: name, the text replaced in src/bounds.jl, by what, the corpus rows (CB…) of which one at least must fail.
import sys
M = [
 ("reading-fault", "        f === nothing && return clean(call)::CC.CallMeta", "        return clean(call)::CC.CallMeta", "1 2 3 5 6"),
 ("reading-one-arm", "        specs, why = ask_below(st, gen, m.sig) ? (Any[sig], \"\") : narrowed_arm(st, sig, m)", "        specs, why = ask_below(st, gen, m.sig) ? (Any[sig], \"\") : read && !ask_below(st, gen, m.sig) ? (nothing, \"\") : narrowed_arm(st, sig, m)", "1 2 3 4"),
 ("reading-generated", " && !isdefined(m, :generator) && !CC.is_nospecializeinfer(m)", "", "6"),
 ("reading-kept", "        names(P, g) && continue\n", "        continue\n", "9 10"),
 ("given-branch", "    (own_frame(st, me) || (julia_frame(st, me) && !isempty(frame_given(st, me)))) || return nothing", "    own_frame(st, me) || return nothing", "4"),
 ("given-own-linked", "            isempty(es) || link!(st, sv, es)\n", "", "17"),
 ("box-not-read", "    boxed === nothing || return box_call(interp, st, sv, boxed..., atype, max_methods)\n", "", "14 15 16 17"),
 ("box-result", "            ask_below(st, t, sig[2]) || fault!(", "            true || fault!(", "14 16"),
 ("box-signature", "    isempty(As) && return nothing\n", "    return nothing\n", "18 19"),
 ("own-linked", "            read_own!(st, sv, CC.specialize_method(mkmatch(atype, m, true))) && continue", "            continue", "11"),
 ("own-linked-reach", "!read_here(st, m) && read_own!(st, sv, mi) && continue", "!read_here(st, m) && continue", "11"),
 ("default-entries", "        elseif is_default(m)\n", "        elseif false\n", "20"),
 ("arms-unpinned", "            swaps!(st, sub, info.atype, (info.results[i]::Core.MethodMatch).spec_types) || return false\n            D = try substitute(C, sub) catch; C end\n            return D !== C && any(x -> x === D, Cs)", "            return true", "30 32 33"),
 ("arms-two", "return get!(sub, b, a) === a", "return (sub[b] = a; true)", "33"),
 ("arm-anothers", "!holds_standin(st, spec) && any(x -> (x::Core.MethodMatch).method === one, matches(G)) && continue", "continue", "5 34 26 3"),
 ("by-set", "    covered(atype) && return nothing\n", "    return nothing\n", "37 38 36"),
 ("tie", "    x === nothing ? fault!(st, sv, :notyet, fm, Msg(\"not yet: the variables of a method at \", spec, \" (\", m.name, \")\")) : push!(ms, x)", None, ""),
 ("bound-of", "    return holds_standin(st, B) ? first(generalize(st, B)) : B\n", "    return B\n", "22 23 24 25 26"),
 ("egal", "    return CC.Conditional(slot, then, other === Union{} ? xt : other)", "    return CC.Conditional(slot, then, then)", "28 29"),
 ("assume-given", "given !== nothing ? !(f.kind in ASSUMED_KINDS) :", "given !== nothing ? false :", "42 43"),
 ("assume-own", "    if within(fm, st.root)\n        fault!(st, sv, :assumed,", "    if within(fm, st.root)\n        false && fault!(st, sv, :assumed,", "44"),
 ("assume-any", "            whole && leaves_dispatch(st, a) && fault!(", "            false && fault!(", "41"),
 ("assume-any-closed", ": !whole && f.kind === :dispatch, fs)", ": false, fs)", "41"),
 ("assume-raises", "        call.rt === Union{} && append!(keep, fs)\n", "", "45"),
]
M = [m for m in M if m[2] is not None]
if __name__ == '__main__':
    if sys.argv[1] == 'list': print('\n'.join(m[0] for m in M))
    else:
        m = next(m for m in M if m[0] == sys.argv[1]); p = sys.argv[2]; s = open(p).read()
        assert s.count(m[1]) == 1, (m[0], s.count(m[1]))
        open(p, 'w').write(s.replace(m[1], m[2])); print(' '.join(f'cb{int(x):02d}' for x in m[3].split()))
