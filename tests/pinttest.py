"""pinttest.py gen k n | check k n : PINT on random pictures compared with a model"""
import random, sys, os
k, n = int(sys.argv[2]), int(sys.argv[3])
os.makedirs('pic', exist_ok=True)
def bmp(m5, g):
    b = bytearray(8000)
    for y in range(200):
        for x in range(160 if m5 else 320):
            v = g[y][x]
            if m5: b[(y//8)*320+(x//4)*8+y%8] |= v << (6-2*(x%4))
            else: b[(y//8)*320+(x//8)*8+y%8] |= v << (7-x%8)
    return bytes(b)
def case(i):
    r = random.Random(i*7+1); m5 = i % 2; W = 160 if m5 else 320; kind = i//2 % 5; mx = 3 if m5 else 1
    if kind == 0: g = [[r.randint(1, mx) if r.random() < .3 else 0 for _ in range(W)] for _ in range(200)]
    elif kind == 1: g = [[r.randint(1, mx) if r.random() < .41 else 0 for _ in range(W)] for _ in range(200)]
    elif kind == 2:                      # blocks of random size
        g = [[0]*W for _ in range(200)]
        for _ in range(150):
            a, b, w, h, c = r.randrange(W), r.randrange(200), r.randrange(1, 60), r.randrange(1, 40), r.randint(0, mx)
            for y in range(b, min(200, b+h)):
                for x in range(a, min(W, a+w)): g[y][x] = c
    elif kind == 3:                      # labyrinth
        g = [[1]*W for _ in range(200)]; s = r.choice((1, 2, 3)); st = [(0, 0)]; g[0][0] = 0; p = 2*s
        def cell(x, y):
            for yy in range(y, min(200, y+s)):
                for xx in range(x, min(W, x+s)): g[yy][xx] = 0
        cell(0, 0); seen = {(0, 0)}
        while st:
            x, y = st[-1]
            o = [(x+dx, y+dy) for dx, dy in ((p,0),(-p,0),(0,p),(0,-p)) if 0 <= x+dx < W and 0 <= y+dy < 200 and (x+dx, y+dy) not in seen]
            if not o: st.pop(); continue
            q = r.choice(o); seen.add(q); st.append(q); cell(*q); cell((x+q[0])//2, (y+q[1])//2)
    else: g = [[mx if (x//r.choice((1, 1)) + y) % 2 and x % 7 else 0 for x in range(W)] for y in range(200)] if i % 4 else [[0]*W for _ in range(200)]
    x, y = r.choice(((0, 0), (W-1, 199), (r.randrange(W), r.randrange(200)), (r.randrange(W), r.randrange(200))))
    if kind == 3: x = y = 0
    old = g[y][x]; c = r.choice([q for q in range(mx+1) if q != old]) if r.random() < .95 else old
    return m5, g, x, y, c
if sys.argv[1] == 'gen':
    t = ''
    for i in range(k, n, 4):
        m5, g, x, y, c = case(i)
        open(f'pic/{i}.in', 'wb').write(bmp(m5, g))
        t += f'''#{i}
10 VM {4+m5}:SCLR:TINT 1,2:TINT 2,4:TINT 3,5
20 IF PEEK(700)=0 THEN 20
30 T=TI:PINT {x*(1+m5)+(i//8%2 if m5 else 0)},{y},{c}:DPOKE 702,TI-T:POKE 701,1
40 GOTO 40
@k
@g pic/{i}.in
@w 2BC 1
@n 40000000
@r 02BD 3
@h pic/{i}.out
'''
    open(f'pint{k}.txt', 'w', newline='\n').write(t)
else:
    rows = [l for l in open(f'pint{k}.out') if l.startswith('RAM')]; bad = 0
    for j, i in enumerate(range(k, n, 4)):
        m5, g, x, y, c = case(i); W = 160 if m5 else 320; old = g[y][x]; cells = set(); cnt = 0
        if old != c:
            st = [(x, y)]; g[y][x] = c
            while st:
                a, b = st.pop(); cnt += 1; cells.add((b//8)*40 + a//(4 if m5 else 8))
                for p, q in ((a+1, b), (a-1, b), (a, b+1), (a, b-1)):
                    if 0 <= p < W and 0 <= q < 200 and g[q][p] == old: g[q][p] = c; st.append((p, q))
        o = open(f'pic/{i}.out', 'rb').read(); v = bytes.fromhex(rows[j].split(':')[1])
        e = bmp(m5, g); wrong = sum(p != q for p, q in zip(o, e))
        A = {o[8000+q] for q in cells}; B = {o[8000+q] for q in range(1000)} ; nA = {o[8000+q] for q in range(1000) if q not in cells}
        C = {o[9000+q] & 15 for q in cells}; nC = {o[9000+q] & 15 for q in range(1000) if q not in cells}
        ok = v[0] == 1 and not wrong and len(A) <= 1 and len(nA) <= 1 and not (A & nA) and (not m5 or (len(C) <= 1 and not C & nC))
        bad += not ok
        print(i, 'OK ' if ok else 'BAD', 'mode', 4+m5, 'pixels', cnt, 'jiffies', v[1]+256*v[2], '' if ok else (v[0], wrong, A, nA, C, nC))
    print('bad', bad)
