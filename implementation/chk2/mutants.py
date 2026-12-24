# chk2: the repairs broken on purpose: name, the text replaced in src/bounds.jl, by what, the corpus rows (CD…) of which one at least must fail.
import sys
M = [
 ("settled-none", "    s === nothing && return true\n    fault!(st, sv, :nomethod, fm, s === atype", "    return true\n    fault!(st, sv, :nomethod, fm, s === atype", "1 2 3 4 5 6"),
 ("settled-one-part", "        stated === nothing && return s\n    end\n    return nothing\nend\nfunction taken(", "        stated === nothing || return nothing\n    end\n    return ss === nothing ? atype : ss[end]\nend\nfunction taken(", "1 2 3 4 5 6 8 9 10"),
 ("settled-any-lookup", "    return !lacks_at(st, gen, G)\nend\nfunction settles!(", "    return G isa Vector && !isempty(G)\nend\nfunction settles!(", "1 2 3 4 5 6"),
 ("given-unread", "        asked = call -> given_calls(call, interp, st, sv, stated[1], atype, max_methods)\n", "", "13"),
 ("given-refused", "    stated = other_package(st, fm) && !isop ? stated_code(st, kft, ft, atype, argtypes, open) : nothing\n", "    stated = nothing\n", "11 12"),
 ("field-unsaid", "            frt === Union{} && fault!(st, sv, :nomethod, fm, Msg(\"a field no type", "            false && fault!(st, sv, :nomethod, fm, Msg(\"a field no type", "18"),
 ("declared-at-any", "    return i <= length(ps) && ps[i] === t\nend\n", "    return i <= length(ps)\nend\n", "13 14 20"),
 ("declared-at-none", "    return i <= length(ps) && ps[i] === t\nend\n", "    return false\nend\n", "19"),
]
if sys.argv[1] == 'list': print('\n'.join(m[0] for m in M)); sys.exit()
m = next(m for m in M if m[0] == sys.argv[1]); s = open(sys.argv[2]).read()
if s.count(m[1]) != 1: print(s.count(m[1]), 'places', file=sys.stderr); sys.exit(1)
open(sys.argv[2], 'w').write(s.replace(m[1], m[2])); print(' '.join(f'cd{int(r):02d}' for r in m[3].split()))
