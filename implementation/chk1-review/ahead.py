# chk1-review: of the programs that pass on the stage, and those of them newly: does the entry build whole at the calls' own types?   ahead.py <files stem…>
import sys, re, collections
def rd(f): return {l.split('\t')[0]: l.rstrip('\n').split('\t') for l in open(f) if l.count('\t') > 4}
for s in sys.argv[1:]:
    a, b = rd(f"logs/{s}-ahead-chk1-snap.tsv"), rd(f"logs/{s}-b-chk1-base.tsv"); t = collections.Counter(); ex = []
    for n, r in a.items():
        if r[2] != "pass": continue
        new = b[n][2] != "pass"; bad = r[3] == "WRONG ACCEPTANCE"
        runs = re.findall(r"BUILD (\w+)([^;]*)", r[6]); st = re.search(r"AHEAD (.*)$", r[6]); st = [x.split(' ')[0] for x in st.group(1).split(', ')] if st else ['raised']
        entry = 'fails' if 'fails' in st else 'unbacked' if 'unbacked' in st else 'builds' if 'builds' in st else 'raised'
        k = 'fails' if any(x[0] == 'fails' for x in runs) else 'builds' if runs and all(x[0] == 'builds' for x in runs) else 'other'
        t[("new" if new else "old", "raises" if bad else "runs", "entry " + entry, "at the call " + k)] += 1
        if k == 'fails': ex.append((n, "new" if new else "old", entry, [x[1][:150] for x in runs if x[0] == 'fails'][:1]))
    print("==", s); [print("  ", v, *k, sep="  ") for k, v in sorted(t.items())]
    for e in ex: print("     ", *e)
