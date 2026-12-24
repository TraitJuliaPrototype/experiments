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
# ordinary packages of the workspace's depot, for (d): an environment beside the project's
real = {'InlineStrings': ('uyj8e', '842dd82b-1e85-43dc-bf29-5d0ee9dffc48', '2.0.1', []), 'OffsetArrays': ('X56VK', '6fe1bfb0-de20-5000-8ca7-80f57d26f881', '1.18.0', []),
        'OrderedCollections': ('sd1va', 'bac558e1-5e72-5ebc-8fee-abe8a469f55d', '2.0.3', []), 'DataStructures': ('IwRP2', '864edb3b-99cc-5e75-8d2d-829cb0a9cfe8', '0.19.6', ['OrderedCollections']),
        'IntervalSets': ('VuYhf', '8197267c-284f-5f27-9208-e0e47529a953', '0.7.15', []), 'FillArrays': ('ZgmTq', '1a297f60-69ca-5386-bcde-b61e274b549b', '1.18.2', ['LinearAlgebra'])}
d = os.path.join(W, 'env-real'); os.makedirs(d, exist_ok=True); dep = os.path.join(H[:H.index('/wt/')], '.julia-depot/packages')
open(os.path.join(d, 'Project.toml'), 'w').write('[deps]\n' + ''.join(f'{p} = "{v[1]}"\n' for p, v in real.items()))
rm = 'julia_version = "1.13.2"\nmanifest_format = "2.0"\n\n' + ''.join(f'[[deps.{p}]]\n' + (f'deps = {v[3]}\n'.replace("'", '"') if v[3] else '') + f'path = "{dep}/{p}/{v[0]}"\nuuid = "{v[1]}"\nversion = "{v[2]}"\n\n' for p, v in real.items())
twm = open(os.path.join(LIB, 'Manifest.toml')).read(); jv = re.search(r'julia_version = "(.*)"', twm)[1]
std = ''.join(x for x in re.split(r'(?=\[\[deps)', twm)[1:] if not x.startswith('[[deps.TraitWorld]]'))
open(os.path.join(d, 'Manifest.toml'), 'w').write(rm + ''.join(x for x in re.split(r'(?=\[\[deps)', twm)[1:] if re.match(r'\[\[deps\.(LinearAlgebra|Libdl|OpenBLAS_jll|libblastrampoline_jll|CompilerSupportLibraries_jll|Artifacts)\]', x)))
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
