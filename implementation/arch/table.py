# E-936: the criteria of README.md applied to a log of rows.sh.     python3 -I table.py logs/rows-<label>.log [-v]
import re, sys, collections
R = collections.defaultdict(list); OK = {}
for l in open(sys.argv[1], errors="replace"):
    f = l.rstrip("\n").split("\t")
    if f[0] == "R": R[f[1], f[2], f[3]].append(dict(zip("recv kind origin inst line part text msg".split(), f[4:])))
    elif f[0] == "OK": OK[f[1]] = [x.split(":") for x in f[2].split()]
fam = {}
for l in open("classes.txt"):
    m = re.match(r"^(\S+)\|real \| ?(.*?):|^(\S+)\|real\|(.*?):", l) or re.match(r"^(\S+?)\|real\W+(\S+?)[:|]", l)
    if m: g = [x for x in m.groups() if x]; fam[g[0]] = g[1].strip()
norm = lambda s: re.sub(r"\d+", "#", re.sub(r"MR_|row_\S+:\d+", "", s))
DEF = ("definition", "definition-error", "declaration")
out = []
for row in dict.fromkeys(k[0] for k in R):
    b_e, g_e, b_o, g_o = (R[row, v, a] for v, a in (("bad", "engine"), ("good", "engine"), ("bad", "other"), ("good", "other")))
    ok = OK.get(row, []); owners = {p for _, p in ok}; oklines = {l for l, _ in ok}
    act = lambda fs: any(x["line"] in oklines and x["recv"] in owners for x in fs)
    def verdict(bad, good, new):      # caught / either / no; `new`: the findings of `bad` that the twin has not
        return ("caught" if not good else "either" if not new or good else "caught") if bad else "no"
    # 1. the engine
    fb = [x for x in b_e if x["kind"].startswith("fault") or x["kind"] in DEF]; fg = [x for x in g_e if x["kind"].startswith("fault") or x["kind"] in DEF]
    ny = lambda x: x["kind"] == "fault:notyet"
    key = lambda x: (x["kind"], norm(x["inst"]), norm(x["msg"]))
    gk = {key(x) for x in fg}; new = [x for x in fb if key(x) not in gk]
    real_b, real_g = [x for x in fb if not ny(x)], [x for x in fg if not ny(x)]
    if real_b: e = "either" if real_g else "caught"
    elif any(ny(x) for x in new): e = "either" if real_g else "caught"
    else: e = "either" if fb else "no"
    ef = [x for x in new] if e == "caught" else []
    sens = e == "either" and act([x for x in new])
    only_ny = e == "caught" and not real_b
    # 2. the alternative (`src`: its log lines; the members' reading is added later, see README)
    def alt(origins, b_o, g_o):
        s = lambda fs: [x for x in fs if (x["origin"] in origins or x["kind"] in DEF) and x["kind"] not in ("asked", "run", "elsewhere", "harness") and x["origin"] != "program"]
        k = lambda x: (norm(x["inst"]), x["recv"])
        gg = {k(x) for x in s(g_o)}; bb = s(b_o); new = [x for x in bb if k(x) not in gg]
        return ("caught" if new else "either" if bb else "no"), new
    s, sf = alt({"strict"}, b_o, g_o); t, tf = alt({"strict", "battery"}, b_o, g_o)
    b_m, g_m = R[row, "bad", "members"], R[row, "good", "members"]
    mm, mf = alt({"strict"}, b_m, g_m); mt, mtf = alt({"strict", "battery"}, b_m, g_m)
    # 3. the program
    p_ = lambda fs: [x for x in fs if x["origin"] == "program" and x["kind"] not in ("run", "elsewhere")]
    pb, pg = p_(b_o), p_(g_o); p = "either" if pb and pg else "caught" if pb else "no"
    run = next((x["msg"] for x in b_o if x["kind"] == "run"), "-"); rung = next((x["msg"] for x in g_o if x["kind"] == "run"), "-")
    c = lambda v: v == "caught"
    out.append(dict(row=row, src="corpus" if "_" in row else row[0], fam=fam.get(row, row), e=e, s=s, t=t, p=p, ea=act(ef), sa=act(sf), ta=act(tf), pa=act(pb if c(p) else []), m=mm, ma=act(mf), mt=mt, mta=act(mtf), sens=sens, only_ny=only_ny, run=run, rung=rung,
                    er="own" if any(x["recv"] in owners for x in ef) else "other"))
fails = lambda o: o["run"].startswith("raises")
C = lambda v: v == "caught"
excl = [o for o in out if not (C(o["e"]) or C(o["s"]) or C(o["t"]) or C(o["p"]) or fails(o))]
print("rows", len(out), "excluded (nothing fails, nobody catches):", *[o["row"] for o in excl])
print("twins whose run raises:", *[o["row"] for o in out if o["rung"].startswith("raises")])
rows = [o for o in out if o not in excl]
if "-v" in sys.argv:
    print(f'{"row":28} {"engine":8}{"line":5}{"strict":8}{"line":5}{"battery":8}{"line":5}{"program":8}{"line":5}{"members":8}{"line":5}{"m+batt":8}{"line":5} the run as written')
    for o in out: print(f'{o["row"][:27]:28} {o["e"] + ("*" if o["only_ny"] else "") + ("+" if o["sens"] else ""):8}{"y" if o["ea"] else "-":5}{o["s"]:8}{"y" if o["sa"] else "-":5}{o["t"]:8}{"y" if o["ta"] else "-":5}{o["p"]:8}{"y" if o["pa"] else "-":5}{o["m"]:8}{"y" if o["ma"] else "-":5}{o["mt"]:8}{"y" if o["mta"] else "-":5} {o["run"][:60]}')
    print("(* : by a `not yet` that the repaired twin has not; + : either way, with a fault at a repair line that the twin has not)")
PRES = {}      # the library's present check (added later): a surface fault or a refusal that the twin has not
for a in sys.argv[2:]:
    if a.endswith(".log"):
        for l in open(a, errors="replace"):
            f = l.rstrip("\n").split("\t")
            if f[0] == "T": PRES[f[1]] = f[4] != "new: " or f[5].startswith("REFUSED")
def summary(name, rows):
    n = len(rows)
    if not n: return
    pc = lambda k, m=n: f"{k}/{m} = {100 * k / m:.0f} %" if m else "-"
    cnt = lambda f: sum(1 for o in rows if f(o))
    either2 = [o for o in rows if C(o["s"]) or C(o["p"])]
    print(f"== {name}: {n} rows")
    print("   caught by: engine", pc(cnt(lambda o: C(o["e"]))), "(either way", cnt(lambda o: o["e"] == "either"), ", of them at a repair line the twin has not", cnt(lambda o: o["sens"]), "); strict", pc(cnt(lambda o: C(o["s"]))), "; with the battery", pc(cnt(lambda o: C(o["t"]))), "; program", pc(cnt(lambda o: C(o["p"]))), "; nobody", cnt(lambda o: not any(C(o[k]) for k in "estp")))
    for lab, E in (("", lambda o: C(o["e"])), ("  [sensitivity: with the either-way rows at a repair line]", lambda o: C(o["e"]) or o["sens"])):
        print("   F1 the engine alone, against strict and program:", pc(cnt(lambda o: E(o) and not C(o["s"]) and not C(o["p"]))), "; against battery and program:", pc(cnt(lambda o: E(o) and not C(o["t"]) and not C(o["p"]))), "; before any program, against strict:", pc(cnt(lambda o: E(o) and not C(o["s"]))), ", against the battery:", pc(cnt(lambda o: E(o) and not C(o["t"]))), lab)
        A = (lambda o: o["ea"]) if not lab else (lambda o: o["ea"] or o["sens"])
        print("   F2 only the engine's report reaches an owner at a repair line, against strict and program:", pc(cnt(lambda o: A(o) and not o["sa"] and not o["pa"])), "; against battery and program:", pc(cnt(lambda o: A(o) and not o["ta"] and not o["pa"])), lab)
    print("   Against: strict or program catches", pc(len(either2)), "; of those at an actionable line", pc(sum(1 for o in either2 if o["sa"] or o["pa"]), len(either2)), "; battery or program catches", pc(cnt(lambda o: C(o["t"]) or C(o["p"]))), "of which actionable", cnt(lambda o: (C(o["t"]) or C(o["p"])) and (o["ta"] or o["pa"])))
    print("   an actionable line: engine", cnt(lambda o: o["ea"]), "strict", cnt(lambda o: o["sa"]), "battery", cnt(lambda o: o["ta"]), "program", cnt(lambda o: o["pa"]))
    print("   which:", *[o["row"] for o in rows if C(o["e"]) and not C(o["s"]) and not C(o["p"])])
    if any(o["m"] != "no" for o in rows):
        print("   ADDED LATER. The engine's own reading, at members in place of the stand-ins: strict", pc(cnt(lambda o: C(o["m"]))), "; with the battery", pc(cnt(lambda o: C(o["mt"]))))
        both = lambda k: [o for o in rows if C(o["e"]) and not C(o[k]) and not C(o["s" if k == "m" else "t"])]
        for k, lab in (("m", "strict"), ("mt", "with the battery")):
            a = both(k); b = [o for o in a if not C(o["p"])]
            print(f"     only the engine at stand-ins, against members {lab}: before any program", pc(len(a)), "; and the program", pc(len(b)), ":", *[o["row"] for o in b])
        print("     strict members or program:", pc(cnt(lambda o: C(o["m"]) or C(o["s"]) or C(o["p"]))), "; battery members or program:", pc(cnt(lambda o: C(o["mt"]) or C(o["t"]) or C(o["p"]))), "; engine or program:", pc(cnt(lambda o: C(o["e"]) or C(o["p"]))), "; all:", pc(cnt(lambda o: any(C(o[k]) for k in ("e", "s", "t", "p", "m", "mt")))))
        print("     an actionable line: members strict", cnt(lambda o: o["ma"]), "with the battery", cnt(lambda o: o["mta"]), "; only the engine at stand-ins reaches the owner at a repair line, against strict members and program:", pc(cnt(lambda o: o["ea"] and not (o["sa"] or o["ma"] or o["pa"]))), "; with the battery:", pc(cnt(lambda o: o["ea"] and not (o["ta"] or o["mta"] or o["pa"]))))
        print("     the engine refuses the row as written in any way (either way counted):", cnt(lambda o: o["e"] != "no"), "; of these alone, against strict members and program:", cnt(lambda o: o["e"] != "no" and not (C(o["m"]) or C(o["s"]) or C(o["p"]))), "; with the battery:", cnt(lambda o: o["e"] != "no" and not any(C(o[k]) for k in ("m", "s", "p", "t", "mt"))))
    if PRES:
        P = lambda o: PRES[o["row"]]
        print("   ADDED LATER. The present check (the engine off):", pc(cnt(P)), "; engine or program:", pc(cnt(lambda o: C(o["e"]) or C(o["p"]))), "; present check, strict or program:", pc(cnt(lambda o: P(o) or C(o["s"]) or C(o["p"]))))
        for lab, X in (("strict and program", ("s", "p")), ("strict members read by the engine's rules, and program", ("s", "p", "m")), ("the same with the battery", ("s", "p", "m", "t", "mt"))):
            a = [o for o in rows if C(o["e"]) and not P(o) and not any(C(o[k]) for k in X)]
            print("     only the engine at stand-ins, against the present check,", lab + ":", pc(len(a)), *[o["row"] for o in a])
        print("     before any program: the engine", cnt(lambda o: C(o["e"])), "; present check and strict members read by the engine's rules", cnt(lambda o: P(o) or C(o["s"]) or C(o["m"])), "; with the battery", cnt(lambda o: P(o) or C(o["t"]) or C(o["mt"])))
    print("   not the engine, but strict or program:", *[o["row"] for o in rows if not C(o["e"]) and (C(o["s"]) or C(o["p"]))])
summary("all", rows)
for s in ("corpus", "C", "O"): summary(s, [o for o in rows if o["src"] == s])
