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
print(f"{'':4}{'accepted':>12}{'wrong, union':>14}{'wrong, box':>12}{'right, kept':>14}{'not defined':>13}{'not called':>12}{'two fit':>10}{'result':>9}{'in plain':>10}{'no end':>9}")
for o in order: c = count[o]; print(f"{o:4}{c['accepted']:>12}{c['wrong']:>14}{c['wrongbox']:>12}{c['kept']:>14}{c['notdefined']:>13}{c['notcalled']:>12}{c['tied']:>10}{c['result']:>9}{c.get('inplain', 0):>10}{c['other']:>9}")
for o in [o + x for o in order for x in ("", ",box", ",result", ",right")]:
    seen = set()
    for n, _, x in sorted(worst.get(o, [])):
        # one example for each set of definitions
        k = x.rsplit("\n", 1)[0]
        if k in seen or len(seen) >= 5: continue
        seen.add(k); print("\n" + (f"right today, and not taken by {o[:-6]}" if o.endswith(",right") else f"another wrong end under {o[:-7]}" if o.endswith(",result") else f"against {o[:-4]}, with a box" if o.endswith(",box") else f"against {o}") + f", size {n}\n{x}")
