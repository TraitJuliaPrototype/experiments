# The engine's lines split by reading, beside the measured split (`split.py -v`'s output is the input).   python3 -I split-read.py <split -v output>
# The rule: a definition is `bound` where its work is only on a type that holds a stand-in (made, found, generalized, narrowed, answered
# at the bound, or a tripwire for one); `mixed` where it serves both and has branches for a stand-in; `keep` where it keeps a verdict or
# an obligation across images and later packages (a check at members stores compiled code, which has Julia's own edges: whether it needs
# these is not known); `members` all else: the calls that raise, known arguments, lookups, notes, reports, the driver's entries.
import sys, re, collections
BOUND = """isstandin holds holds_standin holds_val _holds_type _holds_lat _holds_value holds_lat standin_typeobj gen_of gen_lat mark! mark_stmt!
mark_none! claim! CutVar generalize _cutvar _gen generalized under_bound covers_bound narrow_to! representable place_type substitute narrowed_arm
narrowed_spec mkmatch carries_code settled ask_below ask_meet CONTROL control entry_off DENY_KNOWN SPECIAL_BUILTINS TYPEOF_FNS call_at_standin
callee_unknown bottom_checked abstract_place abstract_args _trip_stop trip_holds trip_collect! operand_type tripwire! TYPED_HEADS UNIFORM
builtin_table test_answer subtype_answer assert_answer known_type_object known_struct isa_branch egal_branch UNIFORM_HEADS standin_in_declared
narrow_ok CC.conditional_change register! register_all! place_seeds DEFAULT_GETPROPERTY default_getproperty other_owner_open_call
check_signatures_of CC.abstract_eval_foreigncall CC.abstract_eval_cfunction CC.abstract_call_builtin CC.builtin_tfunction
holds_standin_lat standin_value at_generalization lat_holds TRIP TRIP_FRAMES TRIP_STMTS TRIP_DONE tripwire tripwire_reset! is_standin_type julias HELD
CC.concrete_eval_eligible CC._hasmethod_tfunc CC.abstract_applicable CUT opaque_callee""".split()
MIXED = """State WorldTables CC.findall CC.abstract_call_known CC.abstract_call_unknown unknown_at CC.abstract_call_gf_by_type check_bounds
CC.abstract_eval_statement_expr CC.abstract_invoke branch_needs_bool! BoundsInterp CC.from_interprocedural! CC.const_prop_call
CC.finishinfer! CC.force_const_prop CC.abstract_call_method CC.abstract_apply""".split()
rows = [l.rstrip("\n").split("\t") for l in open(sys.argv[1])]
rows = [r for r in rows if len(r) == 7]
def name(d):
    d = re.sub(r"^(@\w+ )?(function |mutable struct |struct |const |macro )", "", d)
    return re.match(r"[\w.!]*", d).group(0)
T = collections.Counter(); C = collections.Counter(); hit = set(); L = collections.defaultdict(list)
for k, a, b, d, code, m, bo in rows:
    a, b = int(a), int(b); n = name(d); hit.add(n)
    c = "bound" if n in BOUND else "mixed" if n in MIXED else "keep" if 1662 <= a < 1890 or 3138 <= a < 3222 or 3364 <= a < 3682 or n in ("record_reach!",) else "members"
    T[c] += b - a + 1; C[c] += int(code); L[c].append(f"{n}:{b - a + 1}")
print("by reading, raw lines:", dict(T), "sum", sum(T.values())); print("by reading, lines that make code:", dict(C))
print("names not found:", [n for n in BOUND + MIXED if n not in hit])
for c in L: print(c, " ".join(L[c]))
