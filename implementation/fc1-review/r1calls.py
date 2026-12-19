#!/usr/bin/env python3
"""fc1-review: reader 1's lines in I1's direction, by the stage's class (fc1/reader1class.py's rules, imported), and by
the call the optimized code keeps on a path that returns ("the code's call", '-' where inference's half cleared the bit).
A line whose class is "a fault reached only on a path that raises" while its code keeps a call on a path that returns,
or "a call left to the program's members" while the kept call is not a generic call, is printed for inspection.
    python3 r1calls.py logs/shadow-*.log"""
import sys, re, collections, importlib.util, io, contextlib
CRF_RETURNS, CRF_RAISES, CRF_PROGRAM, CRF_INLINE, CRF_BOTH = 0x1, 0x2, 0x8, 0x20, 0x40
def cls_of(f):
    mode, ccls = f[1], f[2]
    rows = []
    for r in f[-1].split():
        if ':' not in r: continue
        pc, rest = r.split(':', 1); p = rest.split('/')
        try: rows.append((int(p[0]), int(p[1]), int(p[2]), p[3], p[4]))
        except (ValueError, IndexError): pass
    ret = lambda fl: (fl & CRF_RETURNS) and not (fl & CRF_RAISES)
    call = next((x for x in f if x.startswith("the code's call: ")), "the code's call: ?")[17:]
    if any(ret(fl) and fl & CRF_PROGRAM for k, fl, b, c, t in rows): return "program", call, rows
    if mode == 'package' and any(k == 1 and fl == CRF_RETURNS and t == '0+0' for k, fl, b, c, t in rows): return "program(splat)", call, rows
    if mode == 'package' and any(ret(fl) and fl & 0x200 for k, fl, b, c, t in rows): return "open", call, rows
    if mode == 'session' and any(ret(fl) and k in (3, 4, 5) for k, fl, b, c, t in rows): return "op-past-cases", call, rows
    if mode == 'program' and any(ret(fl) and k == 3 for k, fl, b, c, t in rows): return "op-round", call, rows
    if mode == 'program' and any(k == 1 and fl == CRF_RETURNS and t == '0+0' for k, fl, b, c, t in rows): return "splat-nested", call, rows
    if any((fl & CRF_RAISES or not fl & CRF_RETURNS) and (k in (8, 9) or b & 2) for k, fl, b, c, t in rows): return "raises", call, rows
    return "rest", call, rows
C = collections.Counter(); E = collections.defaultdict(list)
fn = lambda call: (re.sub(r'^\d+: ', '', call).split('(')[0].split(' ')[1] if ' == ' in call or ' != ' in call else re.sub(r'^\d+: ', '', call).split('(')[0]) if call not in ('-', '?') else call
for path in sys.argv[1:]:
    for line in open(path, errors='replace'):
        f = line.rstrip('\n').split('\t')
        if f[0] != 'reader1': continue
        codedyn = f[7].strip() == 'false'; recdyn = f[11].strip().startswith('true')
        if not (codedyn and not recdyn): continue
        c, call, rows = cls_of(f)
        kept = 'none kept (inference half)' if call == '-' else 'a call kept on a returning path'
        C[(c, kept)] += 1
        if call != '-' and len(E[(c, fn(call))]) < 3: E[(c, fn(call))].append(f[3][:120] + '  [' + call[:100] + ']  ' + f[-1][:200])
for k, v in sorted(C.items()): print(v, ' | '.join(k))
print('\n# kept calls by class and function')
for (c, g), xs in sorted(E.items()):
    print(c, '|', g)
    for x in xs: print('     ', x)
