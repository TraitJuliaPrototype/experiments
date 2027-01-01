# Adds up the parts of a search: collect.py <folder> <parts>
import sys, re, glob, os
d, parts = sys.argv[1], int(sys.argv[2])
made, count, order, worst, done = 0, {}, [], {}, 0
for i in range(parts):
    if not os.path.exists(f"{d}/{i}.done"): continue
    done += 1
    s = open(f"{d}/{i}.out").read()
    made += int(re.search(r"made (\d+)", s).group(1))
    for l in re.findall(r"^COUNT (.*)$", s, re.M):
        w = l.split(); c = count.setdefault(w[0], {})
        if w[0] not in order: order.append(w[0])
        for k, v in zip(w[1::2], w[2::2]): c[k] = c.get(k, 0) + int(v)
    for o, n, x in re.findall(r"^AGAINST (\S+) size (\d+)\n(.*?)\nEND", s, re.M | re.S): worst.setdefault(o, []).append((int(n), len(x), x))
print(open(f"{d}/head").read().strip()); print(f"parts done: {done} of {parts}; programs made before the later definitions: {made}")
print(f"{'':4}{'accepted':>12}{'wrong':>12}{'right, kept':>14}{'not defined':>13}{'not called':>12}{'ends otherwise':>16}")
for o in order: c = count[o]; print(f"{o:4}{c['accepted']:>12}{c['wrong']:>12}{c['kept']:>14}{c['notdefined']:>13}{c['notcalled']:>12}{c['other']:>16}")
for o in order:
    seen = set()
    for n, _, x in sorted(worst.get(o, [])):
        # one example for each set of definitions
        k = x.rsplit("\n", 1)[0]
        if k in seen or len(seen) >= 8: continue
        seen.add(k); print(f"\nagainst {o}, size {n}\n{x}")
