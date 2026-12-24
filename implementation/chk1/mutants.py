# chk1: the repairs broken on purpose: name, the text replaced in src/bounds.jl, by what, the corpus rows (CB…) of which one at least must fail.
import sys
M = [
 ("reading-one-arm", "    read && foreach(mm -> read_arm!(st, mm), ms)\n", "    read && length(ms) > 1 && deleteat!(ms, 1)\n    read && foreach(mm -> read_arm!(st, mm), ms)\n", "3 61"),
 ("reading-generated", [(" && !isdefined(m, :generator) && !CC.is_nospecializeinfer(m)", ""), ("        isdefined(m, :generator) && fault!(st, sv, :generated, m.module,", "        false && fault!(st, sv, :generated, m.module,")], None, "6"),
 ("own-linked", [("            read_own!(st, sv, CC.specialize_method(mkmatch(atype, m, true))) && continue", "            continue"), ("!read_here(st, m) && read_own!(st, sv, mi) && continue", "!read_here(st, m) && continue")], None, "11 62"),
 ("default-entries", "        elseif is_default(m)\n", "        elseif false\n", "20 57 63"),
 ("egal", "    singleton_const(c) ? test_branch(", "    c isa Const ? test_branch(", "58"),
 ("assume-any", "            whole && leaves_dispatch(st, a) && fault!(", "            false && fault!(", "60"),
 ("assume-any-closed", ": !whole && f.kind === :dispatch, fs)", ": false, fs)", "59"),
 ("declared-constant", "rt isa Const && julia_frame(st, sv) && ask_below", "rt isa Const && ask_below", "64 65 66"),
 ("reading-kept", "        names(P, g) && continue\n", "        continue\n", "9 10"),
 ("given-branch", "    (own_frame(st, me) || (julia_frame(st, me) && !isempty(frame_given(st, me)))) || return nothing", "    own_frame(st, me) || return nothing", "4"),
 ("box-result", "            ask_below(st, t, sig[2]) || fault!(", "            true || fault!(", "14 16"),
 ("box-signature", "    isempty(As) && return nothing\n", "    return nothing\n", "18 19"),
 ("arms-unpinned", "            swaps!(st, sub, info.atype, (info.results[i]::Core.MethodMatch).spec_types) || return false\n            D = try substitute(C, sub) catch; C end\n            return D !== C && any(x -> x === D, Cs)", "            return true", "30 32 33"),
 ("by-set", "    covered(atype) && return nothing\n", "    return nothing\n", "37 38 36"),
 ("bound-of", "    return holds_standin(st, B) ? first(generalize(st, B)) : B\n", "    return B\n", "22 23 24 25 26"),
 ("assume-given", "given !== nothing ? !(f.kind in ASSUMED_KINDS) :", "given !== nothing ? false :", "42 43"),
 ("assume-own", "    if within(fm, st.root)\n        fault!(st, sv, :assumed,", "    if within(fm, st.root)\n        false && fault!(st, sv, :assumed,", "44"),
 ("assume-raises", "        call.rt === Union{} && append!(keep, fs)\n", "", "45"),
]
if __name__ == '__main__':
    if sys.argv[1] == 'list': print('\n'.join(m[0] for m in M))
    else:
        m = next(m for m in M if m[0] == sys.argv[1]); p = sys.argv[2]; s = open(p).read()
        for a, b in (m[1] if m[2] is None else [m[1:3]]):
            assert s.count(a) == 1, (m[0], s.count(a)); s = s.replace(a, b)
        open(p, 'w').write(s); print(' '.join(f'cb{int(x):02d}' for x in m[3].split()))
