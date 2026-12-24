# The twins' passing programs that rest on a conversion Base does not declare: each with what the harness said of it and the conversion.
#     converts.py <tw-*.tsv…>    (identity conversions, `convert(Type{T}, ::T)`, are left out)
import sys, re, collections
def split(s):   # the parameters of a Tuple{…} text
    out, d, cur = [], 0, ''
    for ch in s:
        if ch in '{(': d += 1
        if ch in '})': d -= 1
        if ch == ',' and d == 0: out.append(cur.strip()); cur = ''
        else: cur += ch
    return out + [cur.strip()]
n = collections.Counter(); rows = []
for f in sys.argv[1:]:
    for l in open(f):
        c = l.rstrip('\n').split('\t')
        if len(c) < 8 or not c[2].startswith('pass') or c[2].startswith('passes'): continue
        xs = set()
        for m in re.finditer(r"undeclared (?:typeof\()?convert\)? at Tuple\{typeof\(convert\), (.*?)(?: \| |$)", c[7]):
            p = split(m[1].rstrip('}') + '}' * 0) if False else split(m[1][:-1])
            if len(p) == 2 and p[0] != 'Type{%s}' % p[1]: xs.add('at ' + m[1][:-1])
        for m in re.finditer(r"`([^`]*)` calls (.*?), which the bound", c[7]):
            for q in re.finditer(r"`convert\((.*?)\)`( where \{[^|]*?\}+)?", m[2]):
                p = split(q[1])
                if len(p) == 2 and p[0] != '::Type{%s}' % p[1][2:]: xs.add(m[1] + ': ' + q[1] + (q[2] or ''))
        if xs: n[(c[1], c[3])] += 1; rows.append((c[1], c[3], f.split('/')[-1], c[0], ' ; '.join(sorted(xs))))
print(dict(n))
for r in sorted(rows): print('\t'.join(r))
