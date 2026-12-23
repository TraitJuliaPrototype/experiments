# ne9 (E-805): `join` after 482: which calls are refused, and why. Cases of ../ne9-review/harness.jl:  second.sh's way, CASES=join
E1(ex) = "function e(x::Int)::Int\n    $ex\n    return 0\nend"
ok(n, ex) = c(n, :pass, E1(ex), "e(1)"); bad(n, ex) = c(n, :refuse, E1(ex), "e(1)")
ok("join-vec", "join([x, 2], \",\")"); ok("join-one", "join([x])"); ok("join-strings", "join([\"a\", string(x)], \", \", \" and \")"); ok("join-tuple", "join((x, \"a\"), \"-\")")
ok("join-range", "join(1:3, \" \")"); ok("join-string", "join(\"abc\", \"-\")"); ok("join-gen", "join((string(i) for i in 1:x), \",\")"); ok("join-io", "join(devnull, [x, 2], \",\")"); ok("join-dict", "join(keys(Dict(1 => 2)), \",\")")
ok("join-map", "join(map(string, [x]), \"\")"); ok("join-floats", "join([1.0, 2.0], '|')"); ok("join-int", "join(x)")
bad("join-fun", "join(+)"); bad("join-nothing", "join(nothing)"); bad("join-symbol", "join(:a)"); bad("join-type", "join(Int)")
