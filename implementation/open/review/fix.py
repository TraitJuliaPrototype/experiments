# `f(x)::R where {T} = body` has the result `R where {T}`: written as a function with `end`
import re,sys
for p in sys.argv[1:]:
    t=open(p).read()
    t=re.sub(r'^([^\s#].*?\))::((?:[^\s{}]|\{[^{}]*\})+) where (\{.*?\}+) = (.*)$', lambda m: f"function {m[1]}::{m[2]} where {m[3]}; {m[4]}; end", t, flags=re.M)
    open(p,'w').write(t)
