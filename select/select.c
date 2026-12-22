/* TRIK BASIC command selector: builds TRIK BASIC with chosen commands, without an assembler.
   C64:  cl65 -t c64 -O -o select.prg select.c     (interactive)
   PC:   gcc -O2 -o select.exe select.c            (command line)
   blocks.h is made from trik.s by makeblocks.py, which also describes the format of the stream. */
#include <stdio.h>
#include <string.h>
#include "blocks.h"

#define BASE   0x0801u
#define OUTMAX 0x2000u

unsigned char chosen[NCOM];
unsigned char used[NSYM];               /* Symbol is referenced by something included */
unsigned char taken[NIF];               /* Decisions of the first pass */
unsigned int  addr[NSYM];
unsigned char out[OUTMAX];              /* Program, without the load address */
unsigned int  outlen;                   /* Its length */
unsigned int  codelen;                  /* Length without filler and hello line */

/* One pass through the stream. The first pass decides what is included and finds addresses, like ca65:
   a block is included if some earlier included line uses its symbol. The second one stores the bytes. */
static void pass(unsigned char second_pass)
{
    static unsigned char on[8];         /* Nested conditions */
    const unsigned char *p = stream;
    unsigned char op, n, t, i, level = 0, active = 1, cond = 0;
    unsigned int pc = 0, s, v;

    for (;;) {
        op = *p++;
        if (op == 0) break;
        if (op < 0x80) {                                /* literal bytes */
            if (active) {
                if (second_pass) memcpy(out + pc, p, op);
                pc += op;
            }
            p += op;
        } else if (op < 0x90) {                         /* reference */
            s = ((unsigned int)(op & 1) << 8) | *p++;
            v = 0;
            if (op & 8) {
                v = *p++;
                if (v & 0x80) v |= 0xFF00u;
            }
            if (!active) continue;
            t = (op >> 1) & 3;
            if (second_pass) {
                v = (v + addr[s]) & 0xFFFFu;
                if (t == 0) { out[pc] = (unsigned char)v; out[pc + 1] = (unsigned char)(v >> 8); }
                else if (t == 1) out[pc] = (unsigned char)v;
                else if (t == 2) out[pc] = (unsigned char)(v >> 8);
                else out[pc] = (unsigned char)(v - BASE - pc - 1);
            } else used[s] = 1;
            pc += t ? 1 : 2;
        } else if (op < 0xA0) {                         /* label */
            s = ((unsigned int)(op & 1) << 8) | *p++;
            if (active) addr[s] = BASE + pc;
        } else if (op < 0xB0) {                         /* if */
            t = 0;
            for (n = op & 15; n; --n) {
                s = ((unsigned int)p[0] << 8) | p[1];
                p += 2;
                if (used[s]) t = 1;
            }
            if (second_pass) t = taken[cond]; else taken[cond] = t;
            ++cond;
            on[level++] = active | (t << 1);
            active = active && t;
        } else if (op == 0xB0) {                        /* else */
            t = on[level - 1];
            active = t == 1;
        } else if (op == 0xB1) {                        /* endif */
            active = on[--level] & 1;
        } else if (op == 0xB2) {                        /* tables of commands */
            addr[SYM_FIRSTS] = BASE + pc;
            n = 0; i = 0;
            for (t = 65; t <= 91; ++t) {                /* first command for each letter; numbers, as cc65 changes 'A' */
                if (second_pass) out[pc] = n;
                ++pc;
                for (; i < NCOM && letters[i] == t; ++i) if (chosen[i]) ++n;
            }
            for (t = 0; t < 3; ++t) {
                addr[SYM_FIRSTS + 1 + t] = BASE + pc;
                for (i = 0; i < NCOM; ++i) if (chosen[i]) {
                    if (second_pass) {
                        v = addr[SYM_COM + i];
                        out[pc] = t == 0 ? second[i] : t == 1 ? (unsigned char)v
                                : (unsigned char)((v >> 8) + (flags[i] & 0x80));
                    }
                    ++pc;
                }
            }
        } else if (op == 0xB3) {                        /* page where BASIC begins */
            if (active) {
                if (second_pass) out[pc] = (unsigned char)((codelen >> 8) + 9);
                ++pc;
            }
        } else if (op == 0xB4) {                        /* end of code, fill the page */
            codelen = pc;
            pc = (pc & 0xFF00u) + 0x100;
            if (second_pass) memset(out + codelen, 0, pc - codelen);
        } else {                                        /* difference of two symbols */
            if (active) {
                s = ((unsigned int)p[0] << 8) | p[1];
                v = ((unsigned int)p[2] << 8) | p[3];
                if (second_pass) out[pc] = (unsigned char)(addr[s] - addr[v]);
                else used[s] = used[v] = 1;
                ++pc;
            }
            p += 4;
        }
    }
    outlen = pc;
}

static void prepare(void)               /* First pass: finds the size for chosen commands */
{
    unsigned char i, f = 0;
    memset(used, 0, sizeof used);
    for (i = 0; i < NCOM; ++i) if (chosen[i]) { f |= flags[i]; used[SYM_COM + i] = 1; }
    for (i = 0; i < NFLAG; ++i) if (f & (1 << i)) used[i] = 1;
    pass(0);
}

static unsigned int basicfree(void)     /* The same number as in the hello message */
{
    return 40960u - (((codelen >> 8) + 9) * 256 + 1);
}

#ifdef __CBM__
/* ------------------------------------------------------------------ Commodore 64 */
#include <conio.h>
#include <cbm.h>

#define ROWS 20                         /* 4 columns with 20 commands */

static unsigned char cur;

static void item(unsigned char i)
{
    gotoxy((i / ROWS) * 10, 2 + i % ROWS);
    cputc(i == cur ? '>' : ' ');
    revers(chosen[i]);
    cputs(names[i]);
    revers(0);
}

static void status(void)
{
    prepare();
    gotoxy(0, 22);
    cprintf("Size %u, BASIC bytes free %u  ", outlen + 2, basicfree());
}

static void all(unsigned char v)
{
    unsigned char i;
    memset(chosen, v, NCOM);
    for (i = 0; i < NCOM; ++i) item(i);
}

static void screen(void)
{
    unsigned char i;
    clrscr();
    cputs("TRIK BASIC: select commands");
    for (i = 0; i < NCOM; ++i) item(i);
    gotoxy(0, 23);
    cputs("CRSR move  SPACE select  A all  N none");
    gotoxy(0, 24);
    cputs("S save  Q quit");
}

static void ask(const char *text)
{
    gotoxy(0, 24);
    cclear(39);
    gotoxy(0, 24);
    cputs(text);
}

static void save(void)
{
    static char name[24];
    static char msg[40];
    static const unsigned char head[2] = { BASE & 255, BASE >> 8 };
    unsigned char n = 0, c, bad;
    int r;

    if (memchr(chosen, 1, NCOM) == NULL) {
        ask("Nothing is selected. Press a key");
        cgetc();
        return;
    }

    ask("File name: ");
    cursor(1);
    while ((c = cgetc()) != CH_ENTER) {
        if (c == CH_DEL) { if (n) { --n; gotox(11 + n); cputc(' '); gotox(11 + n); } }
        else if (n < 16 && c >= 32 && c < 0xE0 && (c < 0x80 || c >= 0xC0) && c != ',' && c != ':' && c != '"') { name[n++] = c; cputc(c); }
    }
    cursor(0);
    if (n == 0) return;
    strcpy(name + n, ",p,w");
    ask("Saving...");
    pass(1);
    msg[0] = 0;
    bad = cbm_open(15, 8, 15, "") || cbm_open(2, 8, 2, name);
    if (!bad) {                         /* Without a drive, reading the status would never end */
        bad = cbm_write(2, head, 2) != 2 || cbm_write(2, out, outlen) != (int)outlen;
        cbm_close(2);
        r = cbm_read(15, msg, sizeof msg - 1);
        if (r < 0) r = 0;
        while (r && msg[r - 1] < 32) --r;
        msg[r] = 0;
    }
    cbm_close(15);
    if (msg[0] == '0' && msg[1] == '0' && !bad) ask("Saved. Press a key");
    else { ask(msg[0] ? msg : "Disk drive 8 does not answer"); cputs(" *"); }
    cgetc();
}

int main(void)
{
    unsigned char old, c;
    screen();
    all(1);
    status();
    for (;;) {
        c = cgetc();
        old = cur;
        switch (c) {
            case CH_CURS_DOWN:  if (cur < NCOM - 1) ++cur; break;
            case CH_CURS_UP:    if (cur) --cur; break;
            case CH_CURS_RIGHT: if (cur + ROWS < NCOM) cur += ROWS; break;
            case CH_CURS_LEFT:  if (cur >= ROWS) cur -= ROWS; break;
            case ' ':           chosen[cur] ^= 1; item(cur); status(); break;
            case 'a':           all(1); status(); break;
            case 'n':           all(0); status(); break;
            case 's':           save(); ask("S save  Q quit"); break;
            case 'q':           clrscr(); return 0;
        }
        if (old != cur) { item(old); item(cur); }
    }
}

#else
/* ------------------------------------------------------------------ PC */
#include <stdlib.h>
#include <ctype.h>

int main(int argc, char **argv)
{
    int a, i, off;
    FILE *f;
    if (argc < 3) {
        printf("select output.prg NAME NAME ...      only these commands\n"
               "select output.prg ALL -NAME -NAME    all except these\n\nCommands:");
        for (i = 0; i < NCOM; ++i) printf("%s%s", i % 8 ? " " : "\n", names[i]);
        printf("\n");
        return 1;
    }
    for (a = 2; a < argc; ++a) {
        char *s = argv[a];
        off = *s == '-';
        s += off;
        for (i = 0; s[i]; ++i) s[i] = (char)toupper((unsigned char)s[i]);
        if (!strcmp(s, "ALL")) { memset(chosen, !off, NCOM); continue; }
        for (i = 0; i < NCOM && strcmp(s, names[i]); ++i) ;
        if (i == NCOM) { fprintf(stderr, "Unknown command %s\n", s); return 1; }
        chosen[i] = !off;
    }
    if (!memchr(chosen, 1, NCOM)) { fprintf(stderr, "No commands selected\n"); return 1; }
    prepare();
    if (outlen > OUTMAX) { fprintf(stderr, "Too long\n"); return 1; }
    pass(1);
    f = fopen(argv[1], "wb");
    if (!f) { perror(argv[1]); return 1; }
    fputc(BASE & 255, f);
    fputc(BASE >> 8, f);
    fwrite(out, 1, outlen, f);
    if (fclose(f)) { perror(argv[1]); return 1; }
    printf("%s: %u bytes, %u BASIC bytes free\n", argv[1], outlen + 2, basicfree());
    return 0;
}
#endif
