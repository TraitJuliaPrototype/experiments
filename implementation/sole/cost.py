import sys, collections, statistics as st
D = collections.defaultdict(list); arms = []
for l in open(sys.argv[1], errors="replace"):
    w = l.split()
    if not w: continue
    if w[0] == "IMAGE": D["image " + w[2] + ", MB", w[1]].append(int(w[3]) / 1e6)
    elif w[0] == "LOAD": D["load, s", w[1]].append(float(w[2]))
    elif w[0] == "FIRST": D["first check " + w[2] + ", s", w[1]].append(float(w[3]))
    elif w[0] == "SESSION":
        c = l.rstrip("\n").split(None, 3)[3].split("\t")
        x = [f for f in c if f.replace(".", "", 1).isdigit()]; n = [f for f in c if not f.replace(".", "", 1).isdigit()]
        if x and n: D["session " + n[0] + ", s", w[1]].append(float(x[0])); D["session, sum of run " + w[2], w[1]].append(float(x[0]))
for k, a in D:
    if a not in arms: arms.append(a)
ks = list(dict.fromkeys(k for k, _ in D))
print("%-42s" % "", *("%10s" % a for a in arms))
for k in ks: print("%-42s" % k, *("%10.3f" % ((sum if "sum of" in k else st.median)(D[k, a])) if D[k, a] else "%10s" % "-" for a in arms))
