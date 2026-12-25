# pairs.py A B N DIR SESSION: the medians per input of N runs each of two arms, their sums, and the instances each compiled
import sys, csv, statistics as st
a, b, n, d, s = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4], sys.argv[5]
rd = lambda v, i: [(r[0], float(r[1]), r[3]) for r in list(csv.reader(open(f"{d}/{v}-{s}/{i}.tsv"), delimiter="\t"))[1:]]
nt = lambda v, i: sum(1 for l in open(f"{d}/{v}-{s}/{i}.trace") if "precompile(" in l)
A, B = [rd(a, i) for i in range(1, n + 1)], [rd(b, i) for i in range(1, n + 1)]
print(f"input\t{a}, median of {n}, s\t{b}\tratio\tstatus")
for k in range(len(A[0])):
    x, y = st.median(r[k][1] for r in A), st.median(r[k][1] for r in B)
    print(f"{A[0][k][0]}\t{x:.3f}\t{y:.3f}\t{y / x if x else 0:.2f}\t{A[0][k][2]} | {B[0][k][2]}")
S = lambda R: [round(sum(x[1] for x in r[1:-1]), 2) for r in R]
print(f"SUM {s} the inputs after the start, each run: {a} {S(A)} {b} {S(B)}; medians {st.median(S(A)):.2f} {st.median(S(B)):.2f}")
print(f"COMPILED {s} lines of --trace-compile, each run: {a} {[nt(a, i) for i in range(1, n + 1)]} {b} {[nt(b, i) for i in range(1, n + 1)]}")
