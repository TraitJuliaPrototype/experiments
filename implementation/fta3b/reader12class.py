#!/usr/bin/env python3
"""FT-A3 (b), E-600: reader 12's lines in the shadow logs (the session walk against the record's query), by class.

    python3 reader12class.py logs/shadow-*-<label>.log [-v]

Each line the walk and the record disagree on is put in a class the design names (the plan's §2.1 to §2.3), or in
"unclassified", which the switch's condition (§9) does not allow. Four classes are decided by the entry or the site's
kind, not by the line's call (the Opus review of FT-A3 (b), F3): W1 (the entries CP_Prog1, CP_Prog2, CP_Prog4, or a
`setproperty!` in `refresh!`), W4 (a walk-only site of kind `callee`, or an `Expr`/`Num` call), R2 (an entry whose walk
reached 400 signatures), R3 (an entry with a walk-only `callee` site, or a frame `ODECore._…`). A new difference in those
entries lands in one of them, not in "unclassified": their lines were checked by hand (the stage's README §9 and the
review). Key them on the line (the frame's instance and the call) before this serves another reader's switch. R1 counts
calls compiler §2.7's rule calls left to dispatch, which the code compiles as its cases and `MethodError` (open issue
294). With open issue 294's rule (julia `f294`; E-604, `../f294/README.md` §4.2) the record names none of them: R1 is empty, and
R2's lines of the same rule go too (R2 is keyed on the entry). The classes, in the order they are tried:

walk alone (a site the walk names, the record not):
  W1  §2.3   a call into which constants propagated: the walk reads its instance, the record its constant's frame,
             which the code inlines (CP1, CP2, CP4; `setproperty!` at a constant name)
  W2  rule 2 a special form the optimizer makes a builtin (`!==` at two arguments, `UnionAll` at a `TypeVar`)
  W3  §2.1   a `Callable`'s call, settled (the walk reads the box's call as a call of an unknown function value)
  W5  rule 8 an instance at a signature with a free type variable, which no code compiles (the walk reads it)
  W4  rule 4 a call whose lookup covers it with one case: a callee value of a concrete type, a type's constructor
             (the walk reads the call left in its own code by facts as dispatched)
  W6  rule 8 (open issue 294's rule) in ODECore's front end, below `ODEProblem`'s call of `_problem_of` at a set, which
             the session dispatches (R4): the walk reads the callees at the call's types, code the session reaches by
             dispatch at other types (keyed on the frame; each line checked by hand, f294's README §4.2)
record alone (a site the record names, the walk not):
  R1  rule 5 a lookup that does not cover the call leaves the rest to dispatch (T-202's class; where every match is a
             case the optimizer puts a `MethodError` in the rest, which the walk reads as no call, and the code's bits
             count as left to dispatch: `memoryref` at a union in Base's `_copyto_impl!`)
  R4  rule 4 (open issue 294's rule) a covering lookup at a set the session does not inline, which it dispatches
             (ODECore's `_problem_of`, TraitMakie's kernels `limits`, `barlimits`, `vlimits`; keyed on the line)
  R2  the walk at its bound (400 signatures): the record reads on
  R3  I4     in the instances the code's own edges name (compiled at a `@nospecialize` signature or at a value known by
             its trait, the ODE front end), below calls the walk does not follow or reads at another instance (W4's
             forwarder call); the record follows the code's edges
note: R4 and W6 match on names (the kernels, `_problem_of`, ODECore's frames): a new member of either pattern lands there
  unflagged, so each of their lines is checked by hand (the review of open issue 294's fix).
cause differs (a site both name, the root causes differ):
  C1  §2.1   a joined variable's types, listed in another order
  C2  §2.1   a value from `iterate`, followed to its container (the walk: a field of the iteration's tuple)
  C3  §2.1   the reaching definition is a global (the walk: a value)
  C4  §2.3   the record's chain stops at a call's result where the call reaches its instance and its constant's frame
"""
import sys, re
from collections import Counter, defaultdict

verbose = '-v' in sys.argv
files = [a for a in sys.argv[1:] if a != '-v']
counts = Counter()
examples = {}
unclassified = []
totals = Counter()


def walk_only(entry, frame, kind, cls, text):
    if re.search(r'CP_Prog[124]\.main', entry) or ('refresh!' in frame and 'setproperty!(' in text):
        return 'W1'
    if re.search(r' (!==|UnionAll|TypeVar)\(', text):
        return 'W2'
    if re.search(r'callee \S+ \(::Dynamic\{Callable', text):
        return 'W3'
    if re.search(r'\) where [A-Z]', frame):
        return 'W5'
    if re.search(r'MethodInstance for ODECore\._(core_function|is_identity|problem|problem_of|mass_matrix|system)\(', frame):
        return 'W6'
    if kind == 'callee' or re.search(r'Expr\(|Num\(', text):
        return 'W4'
    return None


def record_only(entry, frame, text, walked, walk_callee_sites):
    if re.search(r'(RT12\.hidden|RT12b\.g|PAbs\.width)\(::Any\)', text) or re.search(r' memoryref\(::Union\{', text):
        return 'R1'
    if re.search(r'(ODECore\._problem_of|PlotCore\.(limits|barlimits|vlimits))\(', text):
        return 'R4'
    if walked >= 400:
        return 'R2'
    if walk_callee_sites or re.search(r'MethodInstance for ODECore\._', frame):
        return 'R3'
    return None


def cause_differs(walk, rec):
    m1 = re.search(r'differs between paths: ([^|]*)$', walk.strip())
    m2 = re.search(r'differs between paths: ([^|]*)$', rec.strip())
    if m1 and m2 and sorted(x.strip() for x in m1.group(1).split(',')) == sorted(x.strip() for x in m2.group(1).split(',')):
        return 'C1'
    if 'a field of Tuple' in walk and 'an element of' in rec:
        return 'C2'
    if 'a value of type' in walk and 'the global' in rec:
        return 'C3'
    if re.search(r'returns \S+$', rec.strip()) and ' at ' in walk:
        return 'C4'
    return None


for f in files:
    pending = defaultdict(list)
    for line in open(f, encoding='utf-8', errors='replace'):
        p = line.rstrip('\n').split('\t')
        if p[0] == 'reader12':
            pending[p[1]].append(p)
        elif p[0] == 'reader12-entry':
            entry = p[1]
            kv = dict(zip(p[2::2], p[3::2]))
            walked = int(kv.get('signatures walked', '0'))
            for k in ('walk', 'record', 'both', 'causes alike'):
                totals[k] += int(kv.get(k, '0'))
            totals['entries'] += 1
            lines = pending.pop(entry, [])
            callee_sites = any(q[2] == 'walk-only' and q[5] == 'callee' for q in lines)
            for q in lines:
                what = q[2]
                if what == 'walk-only':
                    c = walk_only(entry, q[3], q[5], q[6], q[7] if len(q) > 7 else '')
                elif what == 'record-only':
                    c = record_only(entry, q[3], q[7] if len(q) > 7 else '', walked, callee_sites)
                elif what == 'cause differs':
                    c = cause_differs(q[6] if len(q) > 6 else '', q[8] if len(q) > 8 else '')
                else:
                    c = None
                key = (what, c or 'unclassified')
                counts[key] += 1
                examples.setdefault(key, (f, entry, q[3], q[4]))
                if c is None:
                    unclassified.append((f, q))

print('entries %d; walk %d, record %d, both %d, root causes alike %d' %
      (totals['entries'], totals['walk'], totals['record'], totals['both'], totals['causes alike']))
for (what, c), n in sorted(counts.items()):
    print('%-14s %-13s %5d   e.g. %s' % (what, c, n, '  '.join(str(x) for x in examples[(what, c)][1:])[:160]))
print('unclassified %d' % len(unclassified))
if verbose:
    for f, q in unclassified:
        print('  ', f, '\t'.join(q)[:400])
