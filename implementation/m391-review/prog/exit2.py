#!/usr/bin/env python3
# m391-review (E-871): how a script (exit_on_sigint, the default) ends by signals while thread 0 holds interrupts for HOLD s: when, after the
# first signal, by what, whether the exit hook ran, and the most memory it held.   exit2.py <julia> <case> <signals, e.g. TERM or INT,TERM> <gap s>
import subprocess, sys, time, signal, os, resource, threading
J, CASE, SIGS, GAP = sys.argv[1], sys.argv[2], sys.argv[3].split(','), float(sys.argv[4]); H = os.path.dirname(os.path.abspath(__file__))
p = subprocess.Popen([J, '-t', '9,0', '--gcthreads=2', '--startup-file=no', H + '/exit2.jl', CASE], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True)
for l in p.stdout:
    if 'ready' in l: break
def rss():
    try: return int([x for x in open('/proc/%d/status' % p.pid) if x.startswith('VmRSS')][0].split()[1]) // 1024
    except Exception: return 0
time.sleep(0.6); r0 = rss(); peak = [r0]; stop = []
def watch():
    while not stop: peak.append(rss()); time.sleep(0.01)
threading.Thread(target=watch, daemon=True).start()
t0 = time.time()
for i, s in enumerate(SIGS):
    if i: time.sleep(GAP)
    if p.poll() is None: p.send_signal(getattr(signal, 'SIG' + s))
try: out = p.communicate(timeout=25)[0]; end = '%.2f s' % (time.time() - t0)
except subprocess.TimeoutExpired: p.kill(); out = ''; end = 'NOT in 25 s'
stop.append(1)
print('exit2 %s %s: ends %s after the first signal, code %s, the exit hook %s; memory %d MB before, %d MB at most' % (CASE, '+'.join(SIGS), end, p.returncode, 'ran' if 'hook' in out else 'did NOT run', r0, max(peak)))
