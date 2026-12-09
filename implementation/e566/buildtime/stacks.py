#!/usr/bin/env python3
"""W-191 build time: aggregate `perf script` stacks of a trimmed build.

    perf script -i perf.jit.data -F ip,sym | python3 stacks.py [top]
    perf script -i perf.jit.data -F time,ip,sym | python3 stacks.py [top] [window seconds]

With times (the second form), also the parts of each window of the build's time: where each round's time goes.

Each sample's stack is read innermost first. Julia's function names are normalized: `julia_f_123` and `jfptr_f_123`
become `f`; `YY.` and `NOT.` spellings of `#` and `!` are restored. Reports:
- the phase of each sample (the build's own phases: inference by round's driver, the read of the round's code,
  the invalidation between rounds, the verifier, codegen/LLVM, loading);
- within inference, the part (abstract interpretation, optimizer, backedges, caching, IR decoding, GC);
- self and inclusive counts by function;
- for each hot runtime function, the nearest Julia caller.
"""
import re, sys
from collections import Counter

TOP = int(sys.argv[1]) if len(sys.argv) > 1 else 60
WIN = float(sys.argv[2]) if len(sys.argv) > 2 else 0
t0 = None
tcur = None
windows = {}

def norm(s):
    s = s.strip()
    if s.startswith('[unknown]') or not s:
        return '?'
    s = re.sub(r'\+0x[0-9a-f]+$', '', s)
    m = re.match(r'^(?:julia_|jfptr_|japi1_|j_)(.*?)(?:_\d+)?$', s)
    if m:
        s = m.group(1)
        s = s.replace('YY.', '#').replace('NOT.', '!').replace('NOT', '!')
        s = 'J:' + s
    return s

PHASES = [  # (phase, a predicate over the set of names in the stack), first that holds
    ('verifier', lambda st: any('verify_typeinf_trim' in f or 'TrimVerifier' in f or 'verify_codeinstance' in f for f in st)),
    ('closed_note_used!', lambda st: any('closed_note_used' in f for f in st)),
    ('closed_round_report', lambda st: any('closed_round_report' in f for f in st)),
    ('invalidate (closed_build_reinfer!, closed_invalidate_callers!)',
     lambda st: any('closed_invalidate_callers' in f or 'closed_build_reinfer' in f for f in st)),
    ('inference (typeinf_ext_toplevel)', lambda st: any('typeinf_ext_toplevel' in f for f in st)),
    ('codegen/LLVM (jl_create_native, after inference)', lambda st: any('jl_create_native' in f or 'jl_emit' in f or 'llvm' in f.lower() for f in st)),
]
PARTS = [  # within inference, innermost-first match of a marker
    ('store_backedges', ('store_backedges', 'jl_method_table_add_backedge', 'jl_method_instance_add_backedge')),
    ('IR decode (jl_uncompress_ir)', ('jl_uncompress_ir', 'ijl_uncompress_ir', 'jl_decode_value')),
    ('IR encode (maybe_compress_codeinfo)', ('maybe_compress_codeinfo', 'jl_compress_ir')),
    ('optimizer (optimize)', ('J:optimize', 'J:run_passes', 'J:#optimize')),
    ('abstract interpretation (typeinf_local)', ('J:typeinf_local', 'J:abstract_')),
    ('cache (finish!, cache_result!)', ('J:finish!', 'J:#finish!', 'J:cache_result!', 'J:finish_nocycle', 'J:finish_cycle')),
]

phase = Counter(); part = Counter(); selfc = Counter(); incl = Counter(); gc_in_phase = Counter()
callers = {}
HOT = ('jl_method_table_add_backedge', 'ijl_uncompress_ir', 'jl_gc_collect', 'ijl_gc_collect', 'ijl_type_union',
       'jl_type_intersection_env_s', 'ijl_type_intersection_env_s', 'ijl_types_equal', 'jl_subtype_env', 'ijl_subtype_env',
       'jl_invalidate_code_instance', 'ijl_invalidate_code_instance', 'ijl_compress_ir', 'ijl_specializations_get_linfo',
       'ijl_matching_methods', 'jl_mi_cache_insert', 'ijl_mi_cache_insert', 'ijl_rettype_inferred')
n = 0

def flush(stack):
    global n
    if not stack:
        return
    n += 1
    w = None
    if WIN and tcur is not None:
        w = int((tcur - t0) // WIN)
    names = [norm(s) for s in stack]
    st = set(names)
    selfc[names[0]] += 1
    for f in st:
        incl[f] += 1
    ph = 'other (loading, the script)'
    for name, pred in PHASES:
        if pred(st):
            ph = name; break
    phase[ph] += 1
    isgc = any('gc_collect' in f for f in names)
    if isgc:
        gc_in_phase[ph] += 1
    if ph.startswith('inference'):
        pt = 'other'
        if isgc:
            pt = 'GC'
        else:
            for f in names:
                hit = None
                for pname, marks in PARTS:
                    if any(f.startswith(mk) or mk in f for mk in marks):
                        hit = pname; break
                if hit:
                    pt = hit; break
        part[pt] += 1
    if w is not None:
        key = ph if not ph.startswith('inference') else 'inference: ' + pt
        windows.setdefault(w, Counter())[key] += 1
    for i, f in enumerate(names):
        if f in HOT:
            c = next((g for g in names[i + 1:] if g.startswith('J:')), '?')
            callers.setdefault(f, Counter())[c] += 1
            break

stack = []
for line in sys.stdin:
    line = line.rstrip('\n')
    if not line.strip():
        flush(stack); stack = []
        continue
    if not line.startswith((' ', '\t')):
        flush(stack); stack = []   # a sample's header line (with -F time: the sample's time)
        m = re.match(r'^\s*([0-9]+\.[0-9]+):', line)
        if m:
            tcur = float(m.group(1))
            if t0 is None:
                t0 = tcur
        continue
    parts = line.strip().split(None, 1)
    stack.append(parts[1] if len(parts) > 1 else '?')
flush(stack)

def pct(c):
    return f'{100.0 * c / max(n, 1):5.1f}%'
print(f'samples {n}')
print('== phase'); [print(f'{c:8d} {pct(c)}  {k}   (GC {gc_in_phase[k]})') for k, c in phase.most_common()]
print('== within inference'); [print(f'{c:8d} {pct(c)}  {k}') for k, c in part.most_common()]
print('== self, by function'); [print(f'{c:8d} {pct(c)}  {k}') for k, c in selfc.most_common(TOP)]
print('== inclusive, by function'); [print(f'{c:8d} {pct(c)}  {k}') for k, c in incl.most_common(2 * TOP)]
for f, cs in sorted(callers.items(), key=lambda kv: -sum(kv[1].values())):
    print(f'== nearest Julia caller of {f} ({sum(cs.values())} samples)')
    for k, c in cs.most_common(12):
        print(f'{c:8d} {pct(c)}  {k}')
if windows:
    print(f'== by window of {WIN:g} s (samples: the parts with more than 5%)')
    for w in sorted(windows):
        c = windows[w]; tot = sum(c.values())
        parts = ', '.join(f'{k} {100*v/tot:.0f}%' for k, v in c.most_common() if v > 0.05 * tot)
        print(f'{w*WIN:7.0f} s  {tot:6d}  {parts}')
