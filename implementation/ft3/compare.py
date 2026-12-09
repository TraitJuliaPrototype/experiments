# FT-3's control (a): two outputs of plain_results.jl compared, the gensym'd variable names normalized
# (`var"#s5155"` and the like differ between sessions). Methods in one only (the library's own) are counted apart.
#     python3 compare.py <a.txt> <b.txt>
import re, sys
def load(p):
    d = {}
    for l in open(p):
        l = re.sub(r'var"#s\d+"', 'var"#s"', l.rstrip('\n'))
        sig, _, rt = l.rpartition(' => ')
        d.setdefault(sig, []).append(rt)
    return d
a, b = load(sys.argv[1]), load(sys.argv[2])
common = set(a) & set(b)
diff = [s for s in common if sorted(a[s]) != sorted(b[s])]
print(f"{len(common)} signatures in both, {len(diff)} with another result; {len(set(a) - set(b))} only in the first, {len(set(b) - set(a))} only in the second")
for s in sorted(diff)[:20]:
    print("  ", s, a[s], b[s])
