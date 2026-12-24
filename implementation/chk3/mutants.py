# chk3: the repairs broken on purpose: name, the text replaced in src/bounds.jl, by what, the corpus rows (CE…) of which one at least must fail, or `gate`: n263 must.
import sys
M = [
 ("held-none", "                held!(st, n, m, sig, rt)\n", "", "1 2 7 11"),
 ("held-result-only", "            append!(why, function_problems(X, p, kft))\n", "", "12 15"),
 ("held-no-family", "    f === nothing && return nothing\n    vs = IdDict", "    return nothing\n    vs = IdDict", "9"),
 ("held-family-at-the-types", "    return isempty(t.parameters) ? t : t.name.wrapper{Any[freed(q, P, vs)", "    return true ? t : t.name.wrapper{Any[freed(q, P, vs)", "10"),
 ("settled-none", "    open || settled_at!(st, sv, kft, atype, ms, rs)\n", "", "17 18 19"),
 ("settled-its-code-only", "            sure = its || c.rettype === Union{}\n", "            sure = its\n", "17 18"),
 ("hidden-none", "    return any(i -> names_other(ps[i], P, atype), 2:length(ps))\n", "    return false\n", "gate"),
 ("hidden-not-forwarders", "    (is_julias(m.module) || ps[1] === typeof(Core.implements)) && return false\n", "    (is_julias(m.module) || of_library(m)) && return false\n", "gate"),
 ("owner-uncounted", " || (fr isa Module && within(m.module, TW._package_root(fr)))", "", "gate"),
]
if sys.argv[1] == 'list': print('\n'.join(m[0] for m in M)); sys.exit()
m = next(m for m in M if m[0] == sys.argv[1]); s = open(sys.argv[2]).read()
if s.count(m[1]) != 1: print(s.count(m[1]), 'places', file=sys.stderr); sys.exit(1)
open(sys.argv[2], 'w').write(s.replace(m[1], m[2])); print(m[3] if m[3] == 'gate' else ' '.join(f'ce{int(r):02d}' for r in m[3].split()))
