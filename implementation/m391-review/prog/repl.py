#!/usr/bin/env python3
# m391-review (E-872): the REPL on a terminal of its own, as a user has it. Types lines, sends Ctrl-C (byte 3: the terminal's own signal) at
# a moment, and says when the prompt is back and what was shown.   repl.py <julia> <case> [presses] [every s]
import os, pty, sys, time, select, re, signal
J, CASE = sys.argv[1], sys.argv[2]; PRESS = int(sys.argv[3]) if len(sys.argv) > 3 else 1; EVERY = float(sys.argv[4]) if len(sys.argv) > 4 else 0.3
ARGS = [J, '-q', '--startup-file=no', '--color=no'] + os.environ.get('JARGS', '').split()
pid, fd = pty.fork()
if pid == 0:
    os.environ['TERM'] = 'xterm'; os.execv(J, ARGS)
buf = b''
def pump(t):
    global buf
    end = time.time() + t
    while time.time() < end:
        r, _, _ = select.select([fd], [], [], max(0, end - time.time()))
        if r:
            try: d = os.read(fd, 65536)
            except OSError: return False
            if not d: return False
            buf += d
    return True
def clean(b): return re.sub(r'\x1b\[[0-9;?]*[a-zA-Z]|\r', '', b.decode('utf8', 'replace'))
def until(mark, limit):
    t = time.time()
    while time.time() - t < limit:
        if mark in clean(buf): return time.time() - t
        if not pump(0.05): return -1.0
    return None
n = 0
def line(s, limit=60):   # type a line; wait for its own end mark
    global buf, n
    n += 1; buf = b''; os.write(fd, s.encode() + b'\n')
def ask(expr, limit=30):
    global buf, n
    n += 1; m = 'A%dZ' % n; buf = b''
    os.write(fd, ('println("A", %d, "Z ", try; %s; catch e; sprint(showerror, e); end)\n' % (n, expr)).encode())
    w = until(m, limit)
    if w is None: return 'NO ANSWER in %d s' % limit
    pump(0.2); t = clean(buf); return t[t.index(m) + len(m):].split('\n')[0].strip()
until('julia>', 60); pump(0.5); ask('1+1')
bg = CASE.endswith('+bg'); case = CASE.replace('+bg', '')
if bg: ask('(global nbg = 0; global bg = @async(while true; sleep(0.05); global nbg += 1; end); 1)'); ask('sleep(0.3)')
cmds = {'slowio': 'using SlowIO', 'slowspin': 'using SlowSpin', 'sleep': 'sleep(20)', 'pre': 'using SlowPre', 'spawn': 'fetch(Threads.@spawn (t = time(); while time() - t < 5; GC.safepoint(); end))',
        'loop': 'while true; GC.safepoint(); end', 'compile': 'include(ENV["HEAVY"]); heavy(1)', 'refl': 'include(ENV["HEAVY"]); Base.return_types(heavy, (Int,))', 'async': '@sync for i in 1:4; @async sleep(20); end'}
at = float(os.environ.get('AT', '1.0'))
line(cmds[case]); pump(at); t0 = time.time()
for i in range(PRESS):
    os.write(fd, b'\x03')
    if i + 1 < PRESS: pump(EVERY)
w = until('\njulia> ', 60); el = time.time() - t0
if w == -1.0: print('repl %s x%d: THE PROCESS ENDED after %.2f s: %s' % (CASE, PRESS, el, ' / '.join(clean(buf).split('\n')[-6:])[-300:])); sys.exit(0)
pump(0.3); shown = [x.strip() for x in clean(buf).split('\n') if re.search('nterrupt|rror|WARN|orce', x)]
out = 'repl %s x%d: prompt back %s after the first Ctrl-C; shown: %s' % (CASE, PRESS, 'NOT in 60 s' if w is None else '%.2f s' % el, ' | '.join(shown)[:260] or 'nothing')
if case in ('slowio', 'slowspin'):
    M = 'SlowIO' if case == 'slowio' else 'SlowSpin'
    out += '; then `using` again: ' + ask('(Core.eval(Main, :(using %s)); Core.eval(Main, :(%s.DONE[])) ? "initialized" : "NOT initialized")' % (M, M), 40)
if bg: out += '; the background task: ' + ask('(a = nbg; sleep(0.3); istaskdone(bg) ? "DEAD (" * string(typeof(bg.result)) * ")" : nbg > a ? "runs" : "stuck")')
line('while true; GC.safepoint(); end'); pump(0.5); t1 = time.time(); os.write(fd, b'\x03'); w = until('InterruptException', 20)
out += '; the next Ctrl-C: ' + ('DEAD' if w is None else 'works, %.2f s' % (time.time() - t1))
print(out); sys.stdout.flush()
os.kill(pid, signal.SIGKILL); os.waitpid(pid, 0)
