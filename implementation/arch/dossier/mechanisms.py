#!/usr/bin/env python3
"""The diff of sizes.py grouped by mechanism, with the commits whose lines still stand in each.
usage: mechanisms.py <julia tree> [base] ; reads functions.tsv beside it; stdout: the table, and mechanisms.tsv: mechanism, added, file, definition.
The rules are read in order, the first that matches (file, definition) wins. They are a reading of names, not of code: a function that serves
two mechanisms counts for one. Commits: `git blame` over the lines added since the base, by definition; a commit whose lines were all replaced is not seen."""
import re, sys, subprocess, collections, os
tree = sys.argv[1]; base = sys.argv[2] if len(sys.argv) > 2 else "45b6d15e34"; D = os.path.dirname(os.path.abspath(__file__))
R = [
 ("record of calls", r"callrecord\.jl|recordshadow\.jl", r""),
 ("session store, images", r"sessionstore|staticdata|loading\.jl|precompile\.jl|jlapi|init\.c|base/client", r""),
 ("probes, counters, traces", r"", r"^dp_|dispatch_profile|shadow|_stats?$|_stat$|membership_log|_trace$|tracer|debug_|record_dispatch|record_precompile"),
 ("reach (what a call's code reads)", r"", r"reach(?!ing_places)|code_reach"),
 ("member check (first use, the queue)", r"", r"^member_|^jl_member_|verify_failed_member|_yield_waiting|jl_fptr_wait|box_constructor|box_sets|^MEMBER|member_check"),
 ("waits, interrupts, leases", r"engine\.cpp|signals|base/task\.jl|base/lock|threading|scheduler|partr|task\.c|safepoint", r""),
 ("program's check and verifier", r"verifytrim", r""),
 ("program's check and verifier", r"", r"^closed_check|closed_verify|ClosedCheck|closed_drop!|closed_keep|record_decide"),
 ("closed build: members counted in rounds", r"Compiler/", r"^closed_|^Closed|closed_|follow_named|report_named|compile!|collectinvokes|typeinf_ext_toplevel|note_used_type|note_type|Base.iterate"),
 ("closed build: members counted in rounds", r"trimming|aotcompile", r""),
 ("absences, dropped methods, final cells", r"", r"absence|drop|unmet|final|cells|could_meet|could_join|could_lower|lower_bound|patterns_may_meet|absent|relied|negative_fold|names_open_set|pattern_second|bottom_holds|has_lower_bound|early_consteval_world|store_test"),
 ("memberships: declared, activated, ended", r"datatype\.c|gf\.c|method\.c|staticdata", r"membership|activat|replay|related_call|open_set|set_types|bound_variable|bounded_pattern|sig_at_member|match_at_member|could_|index_|set_name|sets?_of|_sets$|candidate|entries_meet|publish_entry|declare_open|enumerable|names_a_set|conflict|ambig"),
 ("sets in the type system", r"src/subtype|src/jltypes|typemap\.c|typelattice|abstractlattice|typelimits|typeutils|promotion|datatype\.c|julia_internal|cgutils|tfuncs", r""),
 ("policy per method, facts, G2", r"facts\.jl|module\.c|effects\.jl|cicache|jloptions|experimental|reflection|inferencestate|effect", r""),
 ("policy per method, facts, G2", r"", r"policy|g2|fact|compilation_sig|INFERENCE_RESTORE|not_fully_typed|CompileMode|RETURN_TYPE|caller_world|cache_lookup"),
 ("declared operations, splits, results", r"base/declared|iotrait|splittable|boot\.jl|method\.c|errorshow|public\.jl|sysimg|inlining|stmtinfo|builtins\.c", r""),
 ("declared operations, splits, results", r"", r"declared|operation|split|callable|Callable|standin|prove_type|evaluate_total|isa_condition|called_for_effect|forwarder"),
 ("recursion judged by definitions", r"", r"type_definitions|carries_module|limited_signature|abstract_call_method|same_type|invoke_disjoint"),
 ("invalidation, method order, lookup", r"gf\.c", r""),
 ("inference and optimizer, other", r"Compiler/", r""),
 ("the rest", r"", r""),
]
R = [(m, re.compile(f), re.compile(d)) for m, f, d in R]
rows = [l.rstrip("\n").split("\t") for l in open(D + "/functions.tsv")][0:]
rows = [(int(a), f, d, int(i)) for a, f, d, i in rows if a.isdigit()]
def mech(f, d): return next(m for m, rf, rd in R if rf.search(f) and rd.search(d))
size = collections.Counter(); files = collections.defaultdict(collections.Counter); n = collections.Counter(); commits = collections.defaultdict(set); byfile = collections.defaultdict(list)
with open(D + "/mechanisms.tsv", "w") as o:
    for a, f, d, i in rows:
        m = mech(f, d); size[m] += a; files[m][f] += a; n[m] += 1; byfile[f].append((i, m)); o.write(f"{m}\t{a}\t{f}\t{d}\n")
old = subprocess.run(["git", "-C", tree, "rev-list", base], capture_output=True, text=True).stdout.split(); old = set(old)
day = {}
for f, L in byfile.items():
    b = subprocess.run(["git", "-C", tree, "blame", "-s", "--abbrev=39", "-l", f"{base}..HEAD", "--", f], capture_output=True, text=True, errors="replace").stdout.splitlines(); L.sort(); k = 0
    for i, l in enumerate(b, 1):
        while k + 1 < len(L) and L[k + 1][0] <= i: k += 1
        h = l.split()[0]
        if h.startswith("^") or h in old: continue
        commits[L[k][1]].add(h)
print("| mechanism | lines added | definitions | commits with a line that stands | files |\n|---|---|---|---|---|")
for m, s in size.most_common(): print(f"| {m} | {s:,} | {n[m]} | {len(commits[m])} | " + ", ".join(f"{os.path.basename(f)} {c:,}" for f, c in files[m].most_common(4)) + " |")
print(f"| all | {sum(size.values()):,} | {sum(n.values())} | {len(set().union(*commits.values()))} | |")
