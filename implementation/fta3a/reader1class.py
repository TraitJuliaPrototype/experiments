# FT-A3 (a), E-598: reader 1's disagreements by the class their rows show (the log lists each row: pc:kind/flags/below/callee/targets)
import sys, re, collections
C = collections.Counter()
for path in sys.argv[1:]:
    for line in open(path):
        f = line.rstrip('\n').split('\t')
        if f[0] != 'reader1': continue
        mode, cls = f[1], f[2]
        codedyn = f[7].strip() == 'false'; codert = f[5].strip() == 'false'
        recsite = f[9].strip() == 'true'; recdyn = f[11].strip() == 'true'
        rows = f[-1].split()
        prog = any((int(r.split(':')[1].split('/')[1]) & 0x8) and (int(r.split(':')[1].split('/')[1]) & 0x1) for r in rows if ':' in r)
        decl = any((int(r.split(':')[1].split('/')[1]) & 0x4) and (int(r.split(':')[1].split('/')[1]) & 0x1) for r in rows if ':' in r)
        raising = any((int(r.split(':')[1].split('/')[1]) & 0x2) for r in rows if ':' in r)
        nomi = any(r.split('/')[-1].endswith('+0') is False for r in rows if ':' in r)
        if cls == 'other' and prog and codedyn and not recdyn: cls = "a call left to the program's members (a package's check)"
        elif cls == 'other' and decl and codedyn and not recdyn: cls = "a call typed by a declaration, the stop's (left to dispatch in the check's code)"
        elif cls == 'other' and raising and codedyn and not recdyn: cls = "a call left to dispatch on a path that only raises (the bit is not by path)"
        elif cls == 'other' and codedyn and not recdyn and nomi: cls = 'a target with no code yet (an instance only)'
        d = ('the code clears nodyncall, the record names none' if codedyn and not recdyn else
             'the record names a call left to dispatch, the code none' if recdyn and not codedyn else
             'nortsite' if codert != recsite else 'other')
        C[(mode, d, cls)] += 1
for k, v in sorted(C.items(), key=lambda x: -x[1]):
    print(v, ' | '.join(k))
