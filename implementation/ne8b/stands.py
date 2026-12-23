# A plain package that stands for one whose check passed. The cases are about the code its methods run, most of which a check
# refuses; since stage ne10 a call of an unchecked package's method is refused before anything rests on it (findings 456, 544).
# The package marks itself read at load; probe.jl marks it again after a fresh check has emptied the engine's tables.
#     python3 stands.py <its directory> <name> <the library's tree>      : a package already written, with no dependency
import re, sys
def source(name, src):
    assert f'module {name}\n' in src, name
    return src.replace(f'module {name}\n', f'''module {name}
import TraitWorld
function STANDS()
    isdefined(TraitWorld, :Bounds) || return nothing
    B = TraitWorld.Bounds; B.PASSED[{name}] = true; B.RESIDUALS[{name}] = 0
    B.READ[{name}] = Base.IdSet{{Method}}(m for (m, _) in TraitWorld._package_methods({name}))
    return nothing
end
__init__() = STANDS()
''', 1)
def stands(P, *names):
    for name in names:
        src, deps = P[name]
        P[name] = (source(name, src), deps + ([] if 'TraitWorld' in deps else ['TraitWorld']))
if __name__ == '__main__':
    d, name, lib = sys.argv[1:4]; f = f'{d}/src/{name}.jl'; s = open(f).read(); open(f, 'w').write(source(name, s))
    uuid = re.search('^uuid = "(.*)"', open(f'{lib}/Project.toml').read(), re.M).group(1)
    open(f'{d}/Project.toml', 'a').write(f'\n[deps]\nTraitWorld = "{uuid}"\n')
