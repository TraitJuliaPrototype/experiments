# pkgs.py <case> <library> <env dir>: the environment of one pair of packages (pkgs/<case>/PkA, PkB), as ../comp/setup.py writes it
import os, re, sys
c, LIB, d = sys.argv[1:]; H = os.path.dirname(os.path.abspath(__file__)); LIB = os.path.abspath(LIB); os.makedirs(d, exist_ok=True)
TW = '7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14'; twm = open(LIB + '/Manifest.toml').read()
std = ''.join(x for x in re.split(r'(?=\[\[deps)', twm)[1:] if not x.startswith('[[deps.TraitWorld]]'))
lpt = open(LIB + '/Project.toml').read(); names = re.findall(r'^(\w+) =', re.search(r'(?s)\[deps\]\n(.*?)(?=\n\[|\Z)', lpt)[1], re.M)
m = 'julia_version = "1.13.2"\nmanifest_format = "2.0"\n\n'; pr = '[deps]\n'
for p in ('PkA', 'PkB'):
    t = open(f'{H}/pkgs/{c}/{p}/Project.toml').read(); u = re.search(r'uuid = "(.*)"', t)[1]
    m += f'[[deps.{p}]]\n' + ('deps = ["TraitWorld"]\n' if 'TraitWorld' in t else '') + f'path = "{H}/pkgs/{c}/{p}"\nuuid = "{u}"\nversion = "0.1.0"\n\n'; pr += f'{p} = "{u}"\n'
v = re.search(r'version = "(.*?)"', lpt)[1]
m += '[[deps.TraitWorld]]\ndeps = ' + str(names).replace("'", '"') + f'\npath = "{LIB}"\nuuid = "{TW}"\nversion = "{v}"\n\n' + std
open(d + '/Manifest.toml', 'w').write(m); open(d + '/Project.toml', 'w').write(pr + f'TraitWorld = "{TW}"\n')
