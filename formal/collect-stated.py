# Adds up the parts of a search by `stated.sh`: collect-stated.py <folder> <parts> [examples of each sort, default 4]
import sys, re, os
d, parts = sys.argv[1], int(sys.argv[2]); shown = int(sys.argv[3]) if len(sys.argv) > 3 else 4
made, done, count, pair, kind, worst, starts = 0, 0, {}, {}, {}, {}, set()
def add(into, line):
    w = line.split(); c = into.setdefault(w[0], {})
    for k, v in zip(w[1::2], w[2::2]): c[k] = c.get(k, 0) + int(v)
for i in range(parts):
    if not os.path.exists(f"{d}/{i}.done"): continue
    done += 1; s = open(f"{d}/{i}.out").read()
    made += int(re.search(r"^made (\d+)", s, re.M).group(1))
    for l in re.findall(r"^COUNT (.*)$", s, re.M): add(count, l)
    for l in re.findall(r"^PAIR (.*)$", s, re.M): add(pair, l)
    starts |= set(re.findall(r"^START .*$", s, re.M))
    for n, k in re.findall(r"^KIND (\d+) (.*)$", s, re.M): kind[k] = kind.get(k, 0) + int(n)
    for o, n, x in re.findall(r"^AGAINST (\S+) size (\d+)\n(.*?)\nEND", s, re.M | re.S): worst.setdefault(o, []).append((int(n), len(x), x))
print(open(f"{d}/head").read().strip()); print(f"parts done: {done} of {parts}; programs made before the later definitions: {made}")
for s in sorted(starts): print(s)
today = next(iter(count.values()))["kept"]
print(f"\n{'':10}{'accepted':>11}{'wrong, union':>14}{'wrong, box':>12}{"right, kept":>13}{"":>7}{'not defined':>13}{'not called':>12}{'two fit':>9}{'result':>8}{'in plain':>10}{'no end':>8}{'unstable':>10}")
for o, c in count.items(): print(f"{o:10}{c['accepted']:>11}{c['wrong']:>14}{c['wrongbox']:>12}{c['kept']:>13}{100*c["kept"]/today if today else 0:>6.1f}%{c['notdefined']:>13}{c['notcalled']:>12}{c['tied']:>9}{c['result']:>8}{c['inplain']:>10}{c['other']:>8}{c['unstable']:>10}")
if pair:
    print(f"\n{'programs:':24}{'both take':>11}{'first alone':>12}{'second alone':>13} |{'calls: same':>13}{'refused':>11}{'not taken':>11}{'other value':>12}{'raise':>8}{'only now':>10}{'in new':>10}{'no box':>10}")
    for o, c in pair.items(): print(f"{o:24}{c['both']:>11}{c['lost']:>12}{c['gained']:>13} |{c['same']:>13}{c['refused']:>11}{c['nottaken']:>11}{c['other']:>12}{c['wrong']:>8}{c['now']:>10}{c['nowmore']:>10}{c['nobox']:>10}")
if kind:
    opts = list(count); rows = sorted({k.split(" | ", 1)[1] for k in kind}, key=lambda k: (k.split(" | ")[1], k))
    print("\nmethods `f` accepted, by the kind of signature and the trait\n" + " " * 62 + "".join(f"{o:>9}" for o in opts))
    for r in rows: print(f"{r:62}" + "".join(f"{kind.get(o + ' | ' + r, 0):>9}" for o in opts))
for o in worst:
    seen = []
    for n, _, x in sorted(worst[o]):
        k = x.rsplit("\n", 1)[0]
        if k in seen or len(seen) >= shown: continue
        seen.append(k); print(f"\n{o}, size {n}\n{x}")
