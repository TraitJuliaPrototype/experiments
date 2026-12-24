# mkenv.py <dir> <library> : ../ft6/env_demo (the demonstrators and plain packages) with another library, and the two proxies.
import sys, os, re
H = os.path.dirname(os.path.abspath(__file__)); d, lib = sys.argv[1], os.path.abspath(sys.argv[2]); E = sys.argv[3] if len(sys.argv) > 3 else 'ft6/env_demo'; os.makedirs(d, exist_ok=True)
U = {'OpsMixed': '2a2a2a2a-0b5a-4000-8000-000000000001', 'OpsElementary': '2a2a2a2a-0b5a-4000-8000-000000000002', 'OpsSub': '2a2a2a2a-0b5a-4000-8000-000000000004', 'OpsControl': '2a2a2a2a-0b5a-4000-8000-000000000003'}; TW = '7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14'
p = open(f'{H}/../{E}/Project.toml').read(); m = open(f'{H}/../{E}/Manifest.toml').read()
old = re.search(r'TraitWorld = \{path = "(.*?)"\}', p)[1]
p = p.replace(old, lib); m = m.replace(old, lib)
def uuid(n):
    b = m.split(f'[[deps.{n}]]')[1].split('[[deps')[0]
    return re.search(r'uuid = "(.*?)"', b)[1]
more = [n for n in ('ForwardDiff', 'CSV', 'DataFrames', 'FixedPointNumbers', 'ColorTypes', 'Statistics') if f'[[deps.{n}]]' in m and f'\n{n} = ' not in p]
p = p.replace('[deps]\n', '[deps]\n' + ''.join(f'{k} = "{v}"\n' for k, v in U.items()) + ''.join(f'{n} = "{uuid(n)}"\n' for n in more), 1)
for k, v in U.items():
    m += f'\n[[deps.{k}]]\ndeps = ["TraitWorld"]\npath = "{H}/proxy/{k}"\nuuid = "{v}"\nversion = "0.1.0"\n'
    open(f'{H}/proxy/{k}/Project.toml', 'w').write(f'name = "{k}"\nuuid = "{v}"\nversion = "0.1.0"\n\n[deps]\nTraitWorld = "{TW}"\n')
open(f'{d}/Project.toml', 'w').write(p); open(f'{d}/Manifest.toml', 'w').write(m)
