# setup.py <work> <library tree> : the environments (Project.toml, Manifest.toml) of the plain and the typed packages, written by hand
# so that Pkg's resolver is not needed. The packages keep their names and UUIDs in both.
import os, sys, re
H = os.path.dirname(os.path.abspath(__file__)); W, LIB = sys.argv[1], os.path.abspath(sys.argv[2])
U = {'Uncertain': '11111111-c0c0-4000-8000-000000000001', 'RingBuffers': '11111111-c0c0-4000-8000-000000000002',
     'SortedMaps': '11111111-c0c0-4000-8000-000000000003', 'Numerics': '11111111-c0c0-4000-8000-000000000004',
     'TextTables': '11111111-c0c0-4000-8000-000000000005', 'Lab': '11111111-c0c0-4000-8000-000000000008', 'LateMember': '11111111-c0c0-4000-8000-000000000006',
     'LateBase': '11111111-c0c0-4000-8000-000000000007'}
TW = '7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14'
deps = {'Numerics': ['RingBuffers'], 'Lab': ['Uncertain', 'RingBuffers', 'SortedMaps', 'Numerics', 'TextTables'], 'LateMember': ['Uncertain', 'RingBuffers', 'SortedMaps', 'Numerics', 'TextTables']}
twm = open(os.path.join(LIB, 'Manifest.toml')).read(); jv = re.search(r'julia_version = "(.*)"', twm)[1]
std = ''.join(x for x in re.split(r'(?=\[\[deps)', twm)[1:] if not x.startswith('[[deps.TraitWorld]]'))
for s in ('plain', 'typed'):
    typed = s == 'typed'; d = os.path.join(W, 'env-' + s + ('-' + os.path.basename(LIB) if typed else '')); os.makedirs(d, exist_ok=True)
    have = [p for p in U if os.path.isdir(os.path.join(H, s, p))]
    m = f'julia_version = "1.13.2"\nmanifest_format = "2.0"\n\n'
    for p in have:
        ds = [x for x in deps.get(p, []) if x in have]
        pj = f'name = "{p}"\nuuid = "{U[p]}"\nversion = "0.1.0"\n\n[deps]\n' + ''.join(f'{x} = "{U[x]}"\n' for x in ds) + (f'TraitWorld = "{TW}"\n' if typed else '')
        f = os.path.join(H, s, p, 'Project.toml')
        if not os.path.exists(f) or open(f).read() != pj: open(f, 'w').write(pj)
        ds = ds + (['TraitWorld'] if typed else [])
        m += f'[[deps.{p}]]\n' + (f'deps = {ds}\n'.replace("'", '"') if ds else '') + f'path = "{os.path.join(H, s, p)}"\nuuid = "{U[p]}"\nversion = "0.1.0"\n\n'
    pr = '[deps]\n' + ''.join(f'{p} = "{U[p]}"\n' for p in have)
    if typed:
        lp = re.search(r'(?s)\[deps\]\n(.*?)(?=\n\[|\Z)', open(os.path.join(LIB, 'Project.toml')).read())[1]
        names = re.findall(r'^(\w+) =', lp, re.M)
        m += f'[[deps.TraitWorld]]\ndeps = {names}\n'.replace("'", '"') + f'path = "{LIB}"\nuuid = "{TW}"\nversion = "{re.search(chr(34).join(["version = ", "(.*?)", ""]), open(os.path.join(LIB, "Project.toml")).read())[1]}"\n\n' + std
        pr += f'TraitWorld = "{TW}"\n'
    open(os.path.join(d, 'Manifest.toml'), 'w').write(m); open(os.path.join(d, 'Project.toml'), 'w').write(pr)
