"""makeblocks.py : converts ../trik.s to blocks.h, used by select.c

Needs ca65 in PATH, or its full name in the variable CA65. The source is assembled several times (complete, and with every single command), and the
listings give the bytes of each source line. The result is a stream of these operations:
  1-127            that many literal bytes follow
  $80+2*t+h, s     reference to symbol h*256+s, t: 0=word 1=low 2=high 3=relative
  $88+2*t+h, s, a  the same with signed addend a
  $90+h, s         label
  $A0+n, n*(h,s)   IF any of n symbols is already referenced
  $B0 ELSE  $B1 ENDIF  $B2 command tables  $B3 high byte of BASIC start  $B4 end of code
  $B5, h,s, h,s    difference of two symbols
  $00              end of stream
Run it again after every change of trik.s."""
import re, subprocess, os, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
CA65 = os.environ.get('CA65', 'ca65')
here = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(here, '..', 'trik.s'), encoding='latin-1', newline='').read().replace('\r\n', '\n')
lines = src.split('\n')
if lines[-1] == '': lines.pop()
DEF = re.compile(r"^defcom '(.)',('.'|\$\w\w),'([SF])',(\w+),([\w+]+)")
TOK = ('END FOR NEXT DATA INPUT# INPUT DIM READ LET GOTO RUN IF RESTORE GOSUB RETURN REM STOP ON WAIT LOAD SAVE '
       'VERIFY DEF POKE PRINT# PRINT CONT LIST CLR CMD SYS OPEN CLOSE GET NEW TAB( TO FN SPC( THEN NOT STEP + - * '
       '/ ^ AND OR > = < SGN INT ABS USR FRE POS SQR RND LOG EXP COS SIN TAN ATN PEEK LEN STR$ VAL ASC CHR$ LEFT$ '
       'RIGHT$ MID$ GO').split()
FLAGS = {'STATEMENTS': 'withcommands', 'FUNCTIONS': 'withfunctions', 'INITFONT': 'withinitfont', 'CLEARATTRIBUTES':
         'withclearattributes', 'INITVOL': 'withinitvol', 'IRQ': 'withirq', 'AUTOSTART': 'withafterautostart'}
FLAGORDER = list(FLAGS)
coms = []
for n, l in enumerate(lines):
    m = DEF.match(l)
    if m:
        b = ord(m[2][1].upper()) if m[2][0] == "'" else int(m[2][1:], 16)
        name = m[1].upper() + (chr(b) if b < 128 else TOK[b - 128])
        name = {'FON': 'FONT', 'WFOR': 'WFORM', 'WFRE': 'WFREQ'}.get(name, name)
        coms.append(dict(line=n, letter=m[1], second=b, func=m[3] == 'F', sym=m[4], flags=m[5].split('+'), name=name))

def strip(l):                                # remove the comment, but not a semicolon in quotes
    q = None
    for i, c in enumerate(l):
        if q: q = None if c == q else q
        elif c == '"' or (c == "'" and l[i + 2:i + 3] == "'"): q = c
        elif c == ';': return l[:i].rstrip()
    return l.rstrip()
code = [strip(l) for l in lines]

# ---- bytes of every line, from the listings
def build(job):
    n, keep = job
    t = '\n'.join(l if keep is None or not DEF.match(l) or i in keep else ';' for i, l in enumerate(lines))
    base = os.path.join(tmp, f'm{n}')
    open(base + '.s', 'w', encoding='latin-1', newline='\n').write(t)
    r = subprocess.run([CA65, '-l', base + '.lst', '-mm', 'near', '-t', 'c64', '-o', base + '.o', base + '.s'], capture_output=True, text=True)
    if r.returncode: sys.exit(r.stderr)
    out, k = {}, -1
    for l in open(base + '.lst', encoding='latin-1').read().split('\n')[4:]:
        m = re.match(r'^[0-9A-F]{6}r? (\d| )', l)
        if not m: continue
        b = l[11:23].split()
        if not (b and not l[24:].strip()): k += 1     # bytes without text continue the previous line
        if b: out.setdefault(k, []).extend(b)
    if k + 1 != len(lines): sys.exit(f'listing has {k+1} lines, source {len(lines)}')
    return out
with tempfile.TemporaryDirectory() as tmp:
    with ThreadPoolExecutor(4) as ex:
        res = list(ex.map(build, enumerate([None] + [{c['line']} for c in coms])))
data = {}
for r in res:
    for k, v in r.items(): data.setdefault(k, v)

# ---- symbols
LABEL = re.compile(r'^\s*([A-Za-z_]\w*):(.*)$')
EQU = re.compile(r'^\s*([A-Za-z_]\w*)\s*=\s*(.+)$')
labels, equ, mac = {}, {}, False
for n, l in enumerate(code):
    if re.match(r'\s*\.macro\b', l): mac = True
    if not mac:
        m = LABEL.match(l)
        if m: labels[m[1]] = n
        elif EQU.match(l) and not l.lstrip().startswith('.'): m = EQU.match(l); equ[m[1]] = m[2]
    if re.match(r'\s*\.endmacro\b', l): mac = False
for s in ('FIRSTS', 'SECOND', 'EXECLOW', 'EXECHI'): labels[s] = -1
IDENT = re.compile(r"\$[0-9A-Fa-f]+|%[01]+|'.'|\"[^\"]*\"|\.?[A-Za-z_]\w*")
def idents(e): return [x for x in IDENT.findall(e) if x[0] not in '$%\'".']
def value(e, env):
    def f(m):
        x = m[0]
        if x[0] == '$': return str(int(x[1:], 16))
        if x[0] == '%': return str(int(x[1:], 2))
        if x[0] == "'": return str(ord(x[1]))
        if x in env: return str(env[x])
        return '(' + str(value(equ[x], env)) + ')'
    return eval(IDENT.sub(f, e).replace('/', '//'))
def islabel(x): return x in labels

symid, order = {}, []
def sid(s):
    if s not in symid: symid[s] = len(order); order.append(s)
    return symid[s]
for f in FLAGORDER: sid(FLAGS[f])
for s in ('FIRSTS', 'SECOND', 'EXECLOW', 'EXECHI'): sid(s)
for c in coms: sid(c['sym'])

# ---- first pass: which labels are needed as symbols
BR = {0x10, 0x30, 0x50, 0x70, 0x90, 0xB0, 0xD0, 0xF0}
ops, mac, skip, depth = [], False, None, []
first = min(c['line'] for c in coms); tablestart = next(i for i, l in enumerate(code) if l.strip() == 'begintable')
tableend = next(i for i, l in enumerate(code) if l.strip() == 'endtable')
n = 0
while n < len(lines):
    l = code[n]; s = l.strip()
    if s.startswith('.macro'): mac = True
    if mac:
        if s.startswith('.endmacro'): mac = False
        n += 1; continue
    if n == tablestart: ops.append(('table',)); n = tableend + 1; continue
    m = re.match(r'\.(ifdef|ifndef|if|else|elseif|endif)\b(.*)', s)
    if m:
        k, e = m[1], m[2]
        if k == 'ifndef' and 'MODEL' in e: depth.append('model')
        elif k == 'ifdef': depth.append('c'); ops.append(('if', [e.strip()]))
        elif k == 'if':
            c = re.findall(r'\.(?:referenced|defined)\s*\((\w+)\)', e)
            if not c or re.sub(r'\.(referenced|defined)\s*\(\w+\)|\.or|\s', '', e): sys.exit(f'line {n+1}: unknown condition {s}')
            depth.append('c'); ops.append(('if', c))
        elif k == 'else':
            if depth[-1] == 'model': depth[-1] = 'modelelse'
            else: ops.append(('else',))
        elif k == 'endif':
            if depth.pop() == 'c': ops.append(('endif',))
        else: sys.exit(f'line {n+1}: {s}')
        n += 1; continue
    m = LABEL.match(l)
    if m: ops.append(('label', m[1])); s = m[2].strip()
    b = data.get(n)
    if b is None:
        if re.match(r'([a-zA-Z]{3})(\s|$)', s) and not EQU.match(l): ops.append(('missing', n))
        n += 1; continue
    if s.startswith('.repeat') or (m and m[1] == 'filler') : n += 1; continue
    if '__LOADADDR__' in s: n += 1; continue
    if s.startswith('.'):
        if s.startswith('.word $801+helloend-hello'): ops.append(('hello',))
        elif 'rr' not in b and not any(islabel(x) for x in idents(s)): ops.append(('lit', [int(x, 16) for x in b]))
        else:
            d, e = s.split(None, 1); pos = 0
            for x in e.split(','):
                size = 2 if d == '.word' else 1
                if 'rr' in b[pos:pos + size] or any(islabel(q) for q in idents(x)): ops.append(('expr', x.strip(), 0 if size == 2 else None, n))
                else: ops.append(('lit', [int(q, 16) for q in b[pos:pos + size]]))
                pos += size
    else:
        op = int(b[0], 16); ops.append(('lit', [op])); arg = s.split(None, 1)[1].strip() if ' ' in s or '\t' in s else ''
        if op in BR: ops.append(('expr', arg, 3, n))
        elif 'rr' in b or any(islabel(x) for x in idents(arg)):
            arg = re.sub(r',\s*[xXyY]$', '', arg)
            ops.append(('expr', arg.lstrip('#') if arg[0] == '#' else arg, 0 if len(b) == 3 else None, n))
        else:
            ops.append(('lit', [int(x, 16) for x in b[1:]]))
    n += 1

# parts that no selection contains (demo song) have no bytes: remove them
def prune(o):
    out, st = [], []
    for x in o:
        if x[0] == 'if': st.append(len(out))
        out.append(x)
        if x[0] == 'endif':
            k = st.pop(); part = out[k:]
            if any(p[0] == 'missing' for p in part):
                if any(p[0] in ('lit', 'expr') for p in part): sys.exit(f'lines without bytes: {[p[1]+1 for p in part if p[0]=="missing"]}')
                del out[k:]
    if any(p[0] == 'missing' for p in out): sys.exit('missing bytes outside of conditions')
    return out
ops = prune(ops)

# ---- second pass: expressions to references
out = []
for x in ops:
    if x[0] != 'expr': out.append(x); continue
    _, e, t, n = x
    e0 = e
    if 'filler-basic' in e: out.append(('base',)); continue
    if t is None:
        m = re.match(r'^\(?([<>])(.*?)\)?$', e) if e[0] == '(' else re.match(r'^([<>])(.*)$', e)
        if not m: sys.exit(f'line {n+1}: {e0}')
        t = 1 if m[1] == '<' else 2; e = m[2].strip()
        if e.count('(') < e.count(')'): e = e[:-1]
    ls = [q for q in idents(e) if islabel(q)]
    if len(ls) == 2 and t == 1 and re.match(r'^\(%s-%s\)$' % tuple(ls), e): out.append(('diff', ls[0], ls[1])); continue
    if len(ls) != 1: sys.exit(f'line {n+1}: {e0}')
    out.append(('ref', t, ls[0], value(e, {ls[0]: 0})))
ops = out

# branches inside of one block need no symbol
res = []; i = 0
def size(x): return {'lit': lambda: len(x[1]), 'ref': lambda: 2 if x[1] == 0 else 1, 'diff': lambda: 1, 'base': lambda: 1}.get(x[0], lambda: 0)()
seg = 0; pos = 0; where = {}; at = []
for x in ops:
    if x[0] in ('if', 'else', 'endif', 'table', 'hello'): seg += 1; pos = 0
    at.append((seg, pos))
    if x[0] == 'label': where[x[1]] = (seg, pos)
    pos += size(x)
for k, x in enumerate(ops):
    if x[0] == 'ref' and x[1] == 3 and where[x[2]][0] == at[k][0]:
        ops[k] = ('lit', [(where[x[2]][1] + x[3] - at[k][1] - 1) & 255])
used = set(FLAGS.values()) | {c['sym'] for c in coms}
for x in ops:
    if x[0] == 'ref': used.add(x[2])
    elif x[0] == 'diff': used |= {x[1], x[2]}
conds = {s for x in ops if x[0] == 'if' for s in x[1]}
never = conds - used
S = bytearray(); lit = []
def flush():
    while lit:
        q = lit[:127]; del lit[:127]; S.append(len(q)); S.extend(q)
def two(s): return [sid(s) >> 8, sid(s) & 255]
nif = 0
for x in ops:
    if x[0] == 'lit': lit += x[1]; continue
    if x[0] == 'label' and x[1] not in used: continue
    flush()
    if x[0] == 'label': S += bytes([0x90 + (sid(x[1]) >> 8), sid(x[1]) & 255])
    elif x[0] == 'ref':
        h, lo = two(x[2])
        if x[3] == 0: S += bytes([0x80 + 2 * x[1] + h, lo])
        else:
            assert -128 <= x[3] < 128, x
            S += bytes([0x88 + 2 * x[1] + h, lo, x[3] & 255])
    elif x[0] == 'if':
        c = [q for q in x[1] if q not in never]; nif += 1
        S.append(0xA0 + len(c))
        for q in c: S += bytes(two(q))
    elif x[0] == 'diff': S += bytes([0xB5] + two(x[1]) + two(x[2]))
    elif x[0] == 'hello':                    # everything from here is constant, and follows the filler
        S.append(0xB4)
        h = ops.index(x)
        p = 0
        for q in ops[h + 1:]:
            if q[0] == 'label' and q[1] == 'helloend': break
            p += size(q)
        a = 0x801 + 4 + p; lit += [a & 255, a >> 8, 0, 0]
    else: S.append({'else': 0xB0, 'endif': 0xB1, 'table': 0xB2, 'base': 0xB3}[x[0]])
flush(); S.append(0)
if len(order) > 511: sys.exit('too many symbols')
def arr(name, v): return f'const unsigned char {name}[] = {{\n' + '\n'.join('  ' + ','.join(map(str, v[i:i + 24])) + ',' for i in range(0, len(v), 24)) + '\n};\n'
with open(os.path.join(here, 'blocks.h'), 'w', newline='\n') as f:
    f.write('/* Generated by makeblocks.py from trik.s, do not edit */\n')
    f.write(f'#define NCOM {len(coms)}\n#define NSYM {len(order)}\n#define NIF {nif}\n#define NFLAG {len(FLAGORDER)}\n')
    f.write(f'#define SYM_FIRSTS {sid("FIRSTS")}\n#define SYM_COM {sid(coms[0]["sym"])}  /* symbols of commands are in the same order as commands */\n')
    f.write('const char * const names[] = {\n' + '\n'.join('  ' + ' '.join(f'"{c["name"]}",' for c in coms[i:i + 8]) for i in range(0, len(coms), 8)) + '\n};\n')
    f.write(arr('letters', [ord(c['letter'].upper()) for c in coms]))
    f.write(arr('second', [c['second'] for c in coms]))
    f.write('/* bit 7=function, others: ' + ', '.join(f'{1 << i}={q}' for i, q in enumerate(FLAGORDER)) + ' */\n')
    f.write(arr('flags', [128 * c['func'] + sum(1 << FLAGORDER.index(q) for q in c['flags']) for c in coms]))
    f.write(arr('stream', list(S)))
if [sid(c['sym']) for c in coms] != list(range(sid(coms[0]['sym']), sid(coms[0]['sym']) + len(coms))): sys.exit('two commands share a routine')
print(len(coms), 'commands,', len(order), 'symbols,', nif, 'conditions,', len(S), 'bytes; never referenced:', sorted(never))
