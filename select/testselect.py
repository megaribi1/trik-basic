"""testselect.py select.exe : compares select with ca65 and ld65 for many selections of commands
Needs both in PATH, or their folder in the variable CC65BIN."""
import random, re, subprocess, sys, os, tempfile
from concurrent.futures import ThreadPoolExecutor
CC = os.environ.get('CC65BIN', '')
sel = os.path.abspath(sys.argv[1])
here = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(here, '..', 'trik.s'), encoding='latin-1', newline='').read().split('\n')
com = [i for i, l in enumerate(src) if re.match(r"defcom '", l)]
names = re.findall(r'"([^"]+)"', re.search(r'names\[\] = \{(.*?)\};', open(os.path.join(here, 'blocks.h')).read(), re.S)[1])
assert len(com) == len(names)
N = len(com); r = random.Random(64)
sets = [{i} for i in range(N)] + [set(range(N)) - {i} for i in range(N)] + [set(range(N))]
for k in range(250): sets.append(set(r.sample(range(N), r.choice((2, 3, 5, 8, 15, 30, 50)))))
def one(job):
    k, s = job; b = os.path.join(tmp, f'q{k}')
    open(b + '.s', 'w', encoding='latin-1', newline='').write('\n'.join(';' + l if i in com and com.index(i) not in s else l for i, l in enumerate(src)))
    p = subprocess.run([os.path.join(CC, 'ca65'), '-mm', 'near', '-t', 'c64', '-o', b + '.o', b + '.s'], capture_output=True, text=True)
    if p.returncode == 0: p = subprocess.run([os.path.join(CC, 'ld65'), '-C', 'c64-asm.cfg', '-S', '$0801', b + '.o', '-o', b + '.prg'], capture_output=True, text=True)
    if p.returncode: return k, 'ca65: ' + p.stderr[:200]
    q = subprocess.run([sel, b + '.out', *([names[i] for i in s] or ['-ALL'])], capture_output=True, text=True)
    if q.returncode: return k, 'select: ' + q.stderr
    x, y = open(b + '.prg', 'rb').read(), open(b + '.out', 'rb').read()
    os.remove(b + '.s')
    return k, None if x == y else f'different: {len(x)} {len(y)} bytes, first at {next((i for i, (u, v) in enumerate(zip(x, y)) if u != v), None)}'
with tempfile.TemporaryDirectory() as tmp:
    with ThreadPoolExecutor(min(8, os.cpu_count() or 4)) as ex: res = list(ex.map(one, enumerate(sets)))
bad = [(k, m) for k, m in res if m]
print(len(sets), 'selections,', len(bad), 'different')
for k, m in bad[:12]: print(sorted(names[i] for i in sets[k])[:8], len(sets[k]), m)
