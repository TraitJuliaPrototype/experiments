#!/usr/bin/env python3
"""fc1 (E-612): reader 1's lines (each recorded code instance's bits against its record's answer) by direction and class.
A line lists the instance's rows as pc:kind/flags/below/callee/targets. The classes, tested in this order:
  in I1's direction (the code clears nodyncall, the record names no call left to dispatch):
  - "a call left to the program's members": a returning row flagged CRF_PROGRAM (a package's check: the program's build
    branches over the members; the verifier and the record take it as resolved, the bit counts the dynamic call);
  - "an operation's, declared or Callable's call past its cases": a returning row of kind 3, 4 or 5 in session code
    (compiler §2.7, traits §14: no fault; the bit counts the dynamic call the inliner leaves past the cases);
  - "a fault reached only on a path that raises": a row that only raises, or a row not on a returning path, holds or
    reaches a call left to dispatch (inference merges every call's effects; the record's rule is by path, §2.7);
  - "a constant's frame": a row read at its constant's frame or at both (open issue 288's class; F5 in a session);
  - "a lookup's cases": a row flagged ambiguous or with unknown static parameters;
  - "a target with no code": a row whose target is an instance alone;
  - "a recursion cycle": a frame finished in a cycle no other class explains (rule 11 shares the answer: none expected);
  - "other".
  The other direction (the record names a call left to dispatch, the bit is set), and nortsite apart.
    python3 reader1class.py [-v] logs/shadow-*.log"""
import sys, re, collections
verbose = '-v' in sys.argv
files = [a for a in sys.argv[1:] if a != '-v']
CRF_RETURNS, CRF_RAISES, CRF_PROGRAM, CRF_INLINE, CRF_BOTH = 0x1, 0x2, 0x8, 0x20, 0x40
CRF_AMBIG, CRF_SPARAMS = 0x400, 0x800
C = collections.Counter(); ex = collections.defaultdict(list)
mask = lambda s: re.sub(r'Opaque(_\d+|\{\d+\}|\d+)', 'Opaque#', s)
for path in files:
    for line in open(path, errors='replace'):
        f = line.rstrip('\n').split('\t')
        if f[0] != 'reader1': continue
        mode, ccls = f[1], f[2]
        codert = f[5].strip() == 'false'; codedyn = f[7].strip() == 'false'
        recsite = f[9].strip() == 'true'; recdyn = f[11].strip().startswith('true')
        rows = []
        for r in f[-1].split():
            if ':' not in r: continue
            pc, rest = r.split(':', 1)
            p = rest.split('/')
            try: rows.append((int(p[0]), int(p[1]), int(p[2]), p[3], p[4]))
            except (ValueError, IndexError): pass
        ret = lambda fl: (fl & CRF_RETURNS) and not (fl & CRF_RAISES)
        if codedyn and not recdyn:
            d = 'I1: the code clears nodyncall, the record names none'
            call = next((x for x in f if x.startswith("the code's call: ")), "the code's call: ?")[17:]
            # (a frame finished in a cycle is named by another class where one explains it: rule 11 shares the record's
            # answer, so a cycle's line left is a member's own disagreement)
            if False: pass
            elif any(ret(fl) and fl & CRF_PROGRAM for k, fl, b, c, t in rows): cls = "a call left to the program's members"
            # (a splat's call the stop at a declaration leaves to the program's members: its nested row, which the line
            # does not list; a returning row of a fact with no flag but returns and no target, debug/other2.jl)
            elif mode == 'package' and any(k == 1 and fl == CRF_RETURNS and t == '0+0' for k, fl, b, c, t in rows):
                cls = "a call left to the program's members"
            elif mode == 'package' and any(ret(fl) and fl & 0x200 for k, fl, b, c, t in rows):
                cls = "a call at an open value in a package's check (the program's build resolves it per member)"
            elif mode == 'session' and any(ret(fl) and k in (3, 4, 5) for k, fl, b, c, t in rows):
                cls = "an operation's, declared or Callable's call past its cases"
            # (a program's check: an operation's call in a round before its set's members are known, the call as it is,
            # inferred again in a later round; the line is the earlier round's code's)
            elif mode == 'program' and any(ret(fl) and k == 3 for k, fl, b, c, t in rows):
                cls = "an operation's call in a check's round before its set's members are known"
            # (a splat whose call its nested row settles, which the line does not list: an operation's, a declared or a
            # Callable's call, the code's dynamic call of it)
            elif mode == 'program' and any(k == 1 and fl == CRF_RETURNS and t == '0+0' for k, fl, b, c, t in rows):
                cls = "a splat's call its nested row settles (a Callable's call)"
            elif any((fl & CRF_RAISES or not fl & CRF_RETURNS) and (k in (8, 9) or b & 2) for k, fl, b, c, t in rows):
                cls = 'a fault reached only on a path that raises'
            elif any(fl & (CRF_INLINE | CRF_BOTH) for k, fl, b, c, t in rows): cls = "a constant's frame"
            elif any(fl & (CRF_AMBIG | CRF_SPARAMS) for k, fl, b, c, t in rows): cls = "a lookup's cases"
            elif any(not t.endswith('+0') for k, fl, b, c, t in rows): cls = 'a target with no code'
            elif any(fl & 0x8000 for k, fl, b, c, t in rows):
                cls = "a target whose code the check keeps none of (decided again, its bits still not known)"
            # (no call left in the optimized code: inference's half; a call evaluated to a constant reaches nothing in the
            # record, rule 3, while inference merges its callee's bits)
            elif call == '-' and any(ret(fl) and k == 7 for k, fl, b, c, t in rows):
                cls = "a call evaluated to a constant (rule 3): inference merges its callee's bits"
            elif ccls == 'a recursion cycle': cls = 'a recursion cycle'
            else: cls = 'other'
        elif recdyn and not codedyn:
            d = 'other way: the record names a call left to dispatch, the bit is set'
            cls = ccls
        elif codert != recsite:
            d = 'nortsite'; cls = ccls
        else:
            d = 'alike'; cls = ccls
        C[(mode, d, cls)] += 1
        call = next((x for x in f if x.startswith("the code's call: ")), '')
        if verbose and len(ex[(mode, d, cls)]) < 6: ex[(mode, d, cls)].append(mask(f[3])[:150] + ('  [' + call[17:120] + ']' if call else ''))
for k, v in sorted(C.items(), key=lambda x: (x[0][1], -x[1])):
    print(v, ' | '.join(k))
    for e in ex.get(k, []): print('      ', e)
