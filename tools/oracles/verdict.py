#!/usr/bin/env python3
"""The oracles' verdicts (W-195a): each oracle's failing items (<out>/<oracle>.fails) against the known exceptions
(known.txt: `<oracle> <issue> <regular expression>`, searched in each line); one verdict line per oracle, and
<out>/summary.md, which an agent reads instead of the logs.
    python3 -I verdict.py <out> <known.txt> [oracle ...]
A verdict: PASS (no failing item), KNOWN(<issues>) (every failing item is a known exception), FAIL (an item no
exception names, or the oracle did not finish). An exception that matched nothing is listed: it may be stale.
Each verdict carries the heads its oracle ran on (its .done: `<date> <s> s | <heads>`); the verdict line says so where they
differ from the run's current heads (heads.txt's julia, TraitWorld, experiments). The record oracle's line carries the
count of invokes into code the session did not keep (a package image's): PASS reads no line there."""
import sys, os, re, collections
out, knownf = sys.argv[1], sys.argv[2]
order = sys.argv[3:] or ['corpus', 'gates', 'lib', 'suites', 'mbuilds', 'base', 'scan', 'record', 'sagc']
known = collections.defaultdict(list)
for l in open(knownf):
    l = l.rstrip('\n')
    if not l.strip() or l.lstrip().startswith('#'):
        continue
    o, issue, rx = l.split(None, 2)
    known[o].append([issue, re.compile(rx), 0])
rd = lambda p: open(p, errors='replace').read() if os.path.exists(p) else ''
heads = rd(os.path.join(out, 'heads.txt')).strip()
cur = ' '.join(re.findall(r'(julia \S+|TraitWorld \S+|experiments \S+)', heads.replace(' (', ' (', 1)))
cur = re.sub(r'julia (\S+) \([^)]*\)', r'julia \1', heads); cur = re.sub(r' vanilla \S+$', '', cur)
lines = []; md = []
for o in order:
    fails = [l for l in rd(os.path.join(out, o + '.fails')).splitlines() if l.strip()]
    counts = rd(os.path.join(out, o + '.counts')).strip().splitlines()
    done = rd(os.path.join(out, o + '.done')).strip()
    unexpected = []; byissue = collections.defaultdict(list)
    for f in fails:
        hit = None
        for k in known[o]:
            if k[1].search(f):
                hit = k; break
        if hit:
            hit[2] += 1; byissue[hit[0]].append(f)
        else:
            unexpected.append(f)
    secs = done.split()[1] if done else '-'
    dh = done.split('|', 1)[1].strip() if '|' in done else '(not recorded)'
    stale = bool(done) and dh != cur
    c1 = counts[0] if counts else ''
    if not done:
        v = 'FAIL'; why = 'not finished'
    elif unexpected:
        v = 'FAIL'; why = '%d unexpected' % len(unexpected)
    elif byissue:
        v = 'KNOWN(%s)' % ', '.join(sorted(byissue)); why = '%d known' % len(fails)
    else:
        v = 'PASS'; why = ''
    extra = ''
    if o == 'record':
        m = re.search(r'invokes whose target\'s code is not kept (\d+)', c1)
        extra = 'NOT READ (code of a package image: %s invokes); ' % (m.group(1) if m else '?')
    lines.append('%-28s %-8s %s%s%s (%s s)%s' % (v, o, (why + '; ') if why else '', extra, c1, secs, ' [heads: %s]' % dh if stale else ''))
    md.append('## %s: %s' % (o, v))
    md.append('')
    md.append('- %s; %s s; logs `%s`' % (why or 'no failing item', secs, os.path.join(out, o + '*')))
    md.append('- heads of this verdict: %s%s' % (dh, ' (**differ from the run\'s: %s**)' % cur if stale else ''))
    if o == 'record':
        md.append('- **Not read:** %s. A PASS says: no line in code this session made; code in a package image has no kept code and is not read.' % extra.strip('; '))
    for c in counts:
        md.append('- ' + c.strip())
    if unexpected:
        md.append('- **Unexpected (%d):**' % len(unexpected))
        for f in unexpected[:40]:
            md.append('  - `%s`' % f[:400].replace('`', "'"))
        if len(unexpected) > 40:
            md.append('  - … %d more in `%s.fails`' % (len(unexpected) - 40, o))
    for issue, fs in sorted(byissue.items()):
        md.append('- Known, %s (%d): %s' % (issue, len(fs), '; '.join('`%s`' % f[:160].replace('`', "'") for f in fs[:3])
                                            + (' …' if len(fs) > 3 else '')))
    stale = [k for k in known[o] if k[2] == 0]
    if stale and done:
        md.append('- Exceptions that matched nothing (stale?): ' + '; '.join('%s `%s`' % (k[0], k[1].pattern) for k in stale))
    md.append('')
summary = ['# Oracles: %s' % os.path.basename(out.rstrip('/')), '', 'Heads: %s' % heads, '',
           'Run: %s' % ' | '.join(l for l in rd(os.path.join(out, 'run.log')).splitlines() if l.startswith('#') or 'all done' in l)[-600:], '',
           '```'] + lines + ['```', ''] + md
open(os.path.join(out, 'summary.md'), 'w').write('\n'.join(summary) + '\n')
print('\n'.join(lines))
