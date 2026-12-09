# An environment that loads a package with the library at another tree (FT-2's controls), from the package's own
# Project.toml and Manifest.toml; no Pkg operation:
#     python3 mkenv.py <label> <package dir, from the workspace root> <library tree, from the workspace root>
#     python3 mkenv.py <label> <environment dir> <library tree> --env    (an environment copied, its paths absolute)
import os, re, sys
R = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
label, pkg, lib = sys.argv[1:4]
pdir = os.path.join(R, pkg)
proj = open(os.path.join(pdir, "Project.toml")).read()
if "--env" in sys.argv:
    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "env-" + label)
    os.makedirs(out, exist_ok=True)
    man = open(os.path.join(pdir, "Manifest.toml")).read()
    man = re.sub(r'(?m)^path = "([^"]+)"', lambda m: 'path = "%s"' % os.path.normpath(os.path.join(pdir, m.group(1))), man)
    parts = re.split(r'(?m)^(?=\[\[deps\.)', man)
    for i, b in enumerate(parts):
        if b.startswith("[[deps.TraitWorld]]"):
            parts[i] = re.sub(r'(?m)^path = "[^"]+"', 'path = "%s"' % os.path.join(R, lib), b)
    open(os.path.join(out, "Manifest.toml"), "w").write("".join(parts))
    open(os.path.join(out, "Project.toml"), "w").write(proj)
    print(out); sys.exit(0)
name = re.search(r'^name\s*=\s*"([^"]+)"', proj, re.M).group(1)
uuid = re.search(r'^uuid\s*=\s*"([^"]+)"', proj, re.M).group(1)
version = re.search(r'^version\s*=\s*"([^"]+)"', proj, re.M)
deps = re.search(r'^\[deps\]\n(.*?)(?:\n\[|\Z)', proj, re.M | re.S).group(1).strip().splitlines()
man = open(os.path.join(pdir, "Manifest.toml")).read()
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "env-" + label)
os.makedirs(out, exist_ok=True)
# every path entry made absolute, the library's pointed at `lib`
def fix(m):
    p = m.group(1)
    return 'path = "%s"' % os.path.normpath(os.path.join(pdir, p))
man = re.sub(r'^path = "([^"]+)"', fix, man, flags=re.M)
# the entries, one block per `[[deps.X]]`: the library's path at `lib`; the package's own added where it is missing
parts = re.split(r'(?m)^(?=\[\[deps\.)', man)
names = [d.split("=")[0].strip() for d in deps]
entry = '[[deps.%s]]\ndeps = [%s]\npath = "%s"\nuuid = "%s"\n%s\n' % (
    name, ", ".join('"%s"' % n for n in names), pdir, uuid, ('version = "%s"' % version.group(1)) if version else "")
have = False
for i, b in enumerate(parts):
    if b.startswith("[[deps.TraitWorld]]"):
        parts[i] = re.sub(r'(?m)^path = "[^"]+"', 'path = "%s"' % os.path.join(R, lib), b)
    if b.startswith("[[deps.%s]]" % name):
        have = True
if not have:
    parts.insert(1, entry + "\n")
man = "".join(parts)
open(os.path.join(out, "Manifest.toml"), "w").write(man)
open(os.path.join(out, "Project.toml"), "w").write('[deps]\n%s = "%s"\n%s\n' % (name, uuid,
    "\n".join(d for d in deps if d.split("=")[0].strip() == "TraitWorld")))
print(out)
