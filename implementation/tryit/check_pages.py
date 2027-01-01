"""Every line of output or input in the pages' blocks must stand in a log of a run:  check_pages.py <design repository> <log ...>
Shortened places (a line `…`) are skipped. Prints the lines that stand in no log; ends with 1 if there are any."""
import re, sys
root, logs = sys.argv[1], sys.argv[2:]
seen = set()
for f in logs:
    for l in open(f, errors="replace"): seen.add(" ".join(l.split()))
bad = n = 0
for page in ("TRY.md", "writeup/intro/one-session.md"):
    for lang, body in re.findall(r"^```(\w*)\n(.*?)^```", open(f"{root}/{page}").read(), re.M | re.S):
        if lang == "sh": continue
        for l in body.splitlines():
            l = " ".join(l.split())
            if l in ("", "…"): continue
            n += 1
            if l not in seen: bad += 1; print(f"{page}: {l}")
print(f"{n} lines, {bad} in no log"); sys.exit(bad > 0)
