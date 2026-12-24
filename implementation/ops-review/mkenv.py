# mkenv.py <dir> <library> [base environment] : ../ops/mkenv.py's environment (TraitWorld, the demonstrators' plain packages) with the packages of pkgs/.
import sys, os, re
H = os.path.dirname(os.path.abspath(__file__)); d, lib = sys.argv[1], os.path.abspath(sys.argv[2]); E = sys.argv[3] if len(sys.argv) > 3 else 'ft3/env_lib'; os.makedirs(d, exist_ok=True)
P = sorted(os.listdir(f'{H}/pkgs')); U = {n: f'2a2a2a2a-0b5a-4000-8000-0000000001{i:02d}' for i, n in enumerate(P)}; TW = '7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14'
p = open(f'{H}/../{E}/Project.toml').read(); m = open(f'{H}/../{E}/Manifest.toml').read()
old = re.search(r'TraitWorld = \{path = "(.*?)"\}', p)[1]; p = p.replace(old, lib); m = m.replace(old, lib)
def uuid(n):
    b = m.split(f'[[deps.{n}]]')[1].split('[[deps')[0]; return re.search(r'uuid = "(.*?)"', b)[1]
more = [n for n in ('ForwardDiff', 'CSV', 'DataFrames', 'FixedPointNumbers', 'ColorTypes', 'Statistics') if f'[[deps.{n}]]' in m and f'\n{n} = ' not in p]
p = p.replace('[deps]\n', '[deps]\n' + ''.join(f'{k} = "{v}"\n' for k, v in U.items()) + ''.join(f'{n} = "{uuid(n)}"\n' for n in more), 1)
for k, v in U.items():
    uses = 'using TraitWorld' in open(f'{H}/pkgs/{k}/src/{k}.jl').read()
    m += f'\n[[deps.{k}]]\n' + ('deps = ["TraitWorld"]\n' if uses else '') + f'path = "{H}/pkgs/{k}"\nuuid = "{v}"\nversion = "0.1.0"\n'
    open(f'{H}/pkgs/{k}/Project.toml', 'w').write(f'name = "{k}"\nuuid = "{v}"\nversion = "0.1.0"\n\n[deps]\n' + (f'TraitWorld = "{TW}"\n' if uses else ''))
open(f'{d}/Project.toml', 'w').write(p); open(f'{d}/Manifest.toml', 'w').write(m)
