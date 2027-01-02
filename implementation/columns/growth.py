# Part 4: each time an operation with `Self` at two places or at the type was added to a trait that already existed, from the git histories.
#   python3 -I growth.py <label>=<repository>:<path>[,<path>] …        (one commit against its parent, no merges; the same change met twice counts once)
import sys, re, subprocess, collections
def git(r, *a): return subprocess.run(['git', '-C', r, *a], capture_output=True, text=True, errors='replace').stdout
def strip(s): return re.sub(r'#[^\n]*', '', re.sub(r'"""(.|\n)*?"""', '', s))
def split_args(s):
    out, d, c = [], 0, ''
    for ch in s:
        if ch in '([{': d += 1
        if ch in ')]}': d -= 1
        if ch == ',' and d == 0: out.append(c.strip()); c = ''
        else: c += ch
    return out + [c.strip()] if c.strip() else out
OP = re.compile(r'^\s*(?:Base\.|Core\.)?(\(?:?[\w.!+\-*/\\<>=≤≥^%]+\)?)\((.*)\)\s*(?:::\s*(.+?))?\s*(?:=.*)?$')
def kinds(name, args, res):           # where an operation has `Self`: a second place, at the type, inside another argument, a plain result
    k = set(); seen = False
    for a in args:
        t = a.split('::', 1)[1].split('=')[0].strip() if '::' in a else ''
        if re.match(r'Type\{(<:)?Self\}', t): k.add('type')
        elif t == 'Self': k.add('two')
        elif re.search(r'\bSelf\b', t): k.add('inside')
    if re.fullmatch(r'Self', res or ''): k.add('result')
    return k
def traits(src):
    src = strip(src); out = {}
    for m in re.finditer(r'^[ \t]*@trait\s+(\w+)([^\n]*?)\bbegin\b', src, re.M):
        i = m.end(); rest = src[i:]; line = rest.split('\n', 1)[0]
        e = re.search(r'\bend\b', line)
        body = line[:e.start()] if e else re.split(r'^[ \t]*end\b', rest, maxsplit=1, flags=re.M)[0]
        ops = {}
        for l in re.split(r'[\n;]', body):
            o = OP.match(l.strip())
            if o: a = split_args(o[2]); ops[o[1] + '(' + ', '.join(x.split('::', 1)[1] if '::' in x else '_' for x in a) + ')' + ('::' + o[3] if o[3] else '')] = kinds(o[1], a, o[3])
        out[m[1]] = (ops, m[2].strip())
    # Base's own: `_base_trait!(Name, (supers…,), ((:op, f, ((:a, :Name), (:b, :Self)), :Result, forward), …))`
    for m in re.finditer(r'^_base_trait!\((\w+), \(([^()]*)\),(.*?)^(?=Core\.@latestworld|_base_trait!|\S)', src, re.M | re.S):
        ops = {}
        for o in re.finditer(r'\(:?([^\s,()]+|\([^()]*\)), [^\s,]+, \(((?:\(:\w+, :[^()]*(?:\([^()]*\))?\),? ?)+)\), (:[\w]+|:\([^()]*\)), (?:true|false)\)', m[3]):
            ts = re.findall(r'\(:\w+, :(\(?[\w{}:]+\)?)\)', o[2]); k = set()
            if 'TypeSelf' in ts: k.add('type')
            if 'Self' in ts: k.add('two')
            if o[3] == ':Self': k.add('result')
            ops[f'{o[1]}({", ".join(ts)}){"::" + o[3][1:]}'] = k
        for o in re.finditer(r'_with(?:_int)?\((.*?)\)\.\.\.', m[3]): ops[f'with_int {o[1]}'] = set()
        out[m[1]] = (ops, m[2])
    return out
closing = lambda ks: bool(ks & {'two', 'type', 'inside'})
for spec in sys.argv[1:]:
    label, rest = spec.split('=', 1); repo, paths = rest.split(':', 1); paths = paths.split(',')
    commits = git(repo, 'log', '--reverse', '--no-merges', '--format=%H %ad %s', '--date=short', '--', *paths).splitlines()
    n = len(commits); grew = []; seen = set(); born = set(); changed = 0; any_op = 0
    for c in commits:
        h, day, subj = c.split(' ', 2)
        old, new = {}, {}
        for f in git(repo, 'diff-tree', '--no-commit-id', '--name-only', '--root', '-r', h, '--', *paths).split('\n'):
            if f.endswith('.jl'):
                a, b = git(repo, 'show', f'{h}^:{f}'), git(repo, 'show', f'{h}:{f}')
                if '@trait' in a or '_base_trait!' in a: old.update(traits(a))
                if '@trait' in b or '_base_trait!' in b: new.update(traits(b))
        for t in new:
            born.add(t)
            if t not in old: continue
            add = [o for o in new[t][0] if o not in old[t][0]]
            if add and (t, tuple(sorted(add))) not in seen: any_op += 1
            k = [(o, new[t][0][o]) for o in add if closing(new[t][0][o]) or 'result' in new[t][0][o]]
            # (an operation rewritten, not new: the same name was there with the same kinds)
            k = [(o, ks) for o, ks in k if not any(p.split('(')[0] == o.split('(')[0] and old[t][0][p] == ks for p in old[t][0])]
            key = (t, tuple(sorted(o for o, _ in k)))
            if k and key not in seen:
                had = any(closing(x) for x in old[t][0].values()); hadr = had or any('result' in x for x in old[t][0].values())
                grew.append((day, h[:10], t, k, had, hadr, len(old[t][0]), subj))
            seen.add(key); seen.add((t, tuple(sorted(add))))
    print(f'\n## {label}: {n} commits, {len(born)} traits met; an operation was added to an existing trait in {any_op} commits')
    for day, h, t, k, had, hadr, no, subj in grew:
        first = 'the first such operation: CLOSES `T <: ' + t + '` under O' if (any(closing(x) for _, x in k) and not had) else 'first with a result `Self` alone (closes under O as the model has it)' if not hadr else 'the trait had one before'
        print(f'- {day} {h} `{t}` ({no} operations before): ' + '; '.join(f'`{o}` [{", ".join(sorted(ks))}]' for o, ks in k) + f'. {first}. "{subj[:90]}"')
