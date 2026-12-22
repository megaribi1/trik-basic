"""mtotest.py gen | check file : random windows compared with a model"""
import random, sys
random.seed(64)
cases = []
fixed = [(0, 0, 39, 24), (0, 0, 0, 0), (5, 3, 5, 20), (2, 7, 30, 7), (39, 24, 39, 24), (0, 0, 39, 0), (0, 0, 0, 24), (0, 24, 39, 24)]
for w in fixed:
    for d in range(8):
        cases.append((*w, d))
while len(cases) < 160:
    x1, x2 = sorted(random.randrange(40) for _ in 'ab')
    y1, y2 = sorted(random.randrange(25) for _ in 'ab')
    cases.append((x1, y1, x2, y2, random.randrange(8)))

def model(m, c, blank):
    x1, y1, x2, y2, d = c
    m = list(m)
    old = list(m)
    dx, dy = [(0, 1), (0, -1), (1, 0), (-1, 0)][d & 3]
    w, h = x2 - x1 + 1, y2 - y1 + 1
    for y in range(h):
        for x in range(w):
            sx, sy = x + dx, y + dy
            out = not (0 <= sx < w and 0 <= sy < h)
            v = blank if out and d < 4 else old[(y1 + sy % h) * 40 + x1 + sx % w]
            m[(y1 + y) * 40 + x1 + x] = v
    return m

S = [(i * 7 + i // 40 * 3) & 255 for i in range(1024)]
C = [(i * 5 + i // 40) & 15 for i in range(1024)]
if sys.argv[1] == 'gen':
    t = ''
    for n, c in enumerate(cases):
        t += '#%d\n10 IF PEEK(700)=0 THEN 10\n20 MTO %d,%d,%d,%d,%d\n30 POKE 701,1\n40 GOTO 40\n@k\n@w 2BC 1\n@p\n@n 400000\n@r 02BD 1\n@r 0400 1024\n@i D800 1024\n' % (n, *c)
    open('mto.txt', 'w', newline='\n').write(t)
else:
    rows = [l for l in open(sys.argv[2]) if l.startswith(('RAM', 'IO'))]
    val = [list(bytes.fromhex(l.split(':')[1])) for l in rows]
    bad = 0
    for n, c in enumerate(cases):
        done, s, k = val[n * 3:n * 3 + 3]
        k = [v & 15 for v in k]
        ok = done == [1] and s == model(S, c, 32) and k == model(C, c, 7)
        if not ok:
            bad += 1
            print('BAD', c, 'done', done, sum(a != b for a, b in zip(s, model(S, c, 32))), sum(a != b for a, b in zip(k, model(C, c, 7))))
    print(len(cases), 'windows,', bad, 'bad')
