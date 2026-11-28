#!/usr/bin/env python3
# W-19 eighth part: the lookup past the counter where the parts T5 to T9b need it. On a part before T7 (no
# `ml_matches_i`): `ml_matches` keeps its guard and calls `ml_matches_i`, the lookup at any world (the body). On
# every part: the ambiguity report's lookup asks `ml_matches_i`, in the entry's world before the counter advances.
import re, sys
p = sys.argv[1] if len(sys.argv) > 1 else 'src/gf.c'
s = open(p).read()
sig = ("(jl_methtable_t *mt, jl_methcache_t *mc,\n"
       "                              jl_tupletype_t *type, int lim, int include_ambiguous,\n"
       "                              int intersections, size_t world, int cache_result,\n"
       "                              size_t *min_valid, size_t *max_valid, int *ambig)")
if 'ml_matches_i(' not in s:
    old = ("static jl_value_t *ml_matches" + sig + "\n{\n"
           "    if (world > jl_atomic_load_acquire(&jl_world_counter))\n"
           "        return jl_nothing; // the future is not enumerable\n")
    assert s.count(old) == 1, 'definition'
    isig = sig.replace("                              ", "                                ")
    new = ("// The lookup at any world, also one past the counter: a declaration asks in its entry's world before the\n"
           "// counter advances to it. `ml_matches` is the lookup at a world tasks can be in.\n"
           "static jl_value_t *ml_matches_i" + isig + ";\n"
           "static jl_value_t *ml_matches" + sig + "\n{\n"
           "    if (world > jl_atomic_load_acquire(&jl_world_counter))\n"
           "        return jl_nothing; // the future is not enumerable\n"
           "    return ml_matches_i(mt, mc, type, lim, include_ambiguous, intersections, world, cache_result,\n"
           "                        min_valid, max_valid, ambig);\n"
           "}\n\n"
           "static jl_value_t *ml_matches_i" + isig + "\n{\n")
    s = s.replace(old, new)
pre_i = 'ml_matches_i(' in open(p).read() and 'static jl_value_t *ml_matches_c(' in s
m = re.search(r'= ml_matches\(mt, NULL, \(jl_tupletype_t\*\)q, -1, 1, 1,\n(\s*)entry_min_world, 0, &min_valid, &max_valid, &ambig\);', s)
if m:
    ind = m.group(1)
    tail = ', NULL);' if 'static jl_value_t *ml_matches_c(' in s else ');'
    s = s[:m.start()] + '= ml_matches_i(mt, NULL, (jl_tupletype_t*)q, -1, 1, 1,\n' + ind + '  entry_min_world, 0, &min_valid, &max_valid, &ambig' + tail + s[m.end():]
else:
    assert 'ml_matches_i(mt, NULL, (jl_tupletype_t*)q' in s, 'the report call'
open(p, 'w').write(s)
print('ok', p)
