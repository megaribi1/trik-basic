# TRIK BASIC

Small, optional extensions for Commodore 64 BASIC: user manual

Author: Prof. Dr. Samir Ribić, Sarajevo, Bosnia and Herzegovina

## Introduction

Commodore 64 BASIC has no commands for graphics, sprites, sound, or even for positioning the cursor. Large extensions solve this, but they are "take it or leave it": they occupy a lot of memory, and a program written with them works only for people who have the same extension.

TRIK BASIC is the successor of SEMBERIA and follows the same idea: "if only I had had this back then". It is different in three ways:

- **It is saved together with your program.** The result is one ordinary file that starts with LOAD and RUN on any Commodore 64.
- **Every command is optional.** If you build TRIK BASIC yourself, you can leave out what you do not need and get the memory back.
- **It is small.** The complete version has 78 commands and functions, takes less than 6 KB, and leaves 33023 bytes for BASIC.

### Why it is called TRIK

"Trik" means "trick" in Bosnian. The name refers to the small trick that joins a BASIC program with the extended interpreter in one file: TRIK BASIC sits at the place where BASIC programs normally begin, and it moves the beginning of your program behind itself. It also refers to the possibility of fitting a very useful set of commands into very little memory:

- About 3 KB (2920 bytes) is enough for 24 commands: AT, BOR, BSAVE, CDEF, DO, DEND, GPRINT, JPOS, KIF, LINPUT, LINT, OVAL, PINT, PON, SCLOSE, SCLR, SDEF, SPOS, TINT, TWAIT, VM, WFORM, WFREQ and WSTOP. They cover graphics, sprites, sound, the joystick and the keyboard.
- Less than 4 KB (3944 bytes) is enough for 57 commands and functions. This selection is in the file model3.inc, which comes with the source code.

The chapter "Building your own version" explains how to choose commands.

### Why the names look strange

Commodore BASIC stores each keyword as a one-byte token. A new keyword would normally need additional code to convert it to a token, and more code to show it in LIST. TRIK BASIC avoids both. Almost every new name is one letter followed by a keyword that BASIC already knows, so the existing ROM routines do all the work.

This required some imagination:

- QSQR is Q + SQR, and draws a Quick SQuaRe region.
- PINT is P + INT, and PaINTs the interior of a closed figure.
- LINT is L + INT, and draws a LINe with Texture.
- PON is P + ON, and turns a Pixel ON.
- RINT, MINT and FINT are the Raster, Music and Flash INTerrupts.
- DEND is D + END, the end of a DO loop.

Only AT, DO and VM are plain letters. The complete list of names is in Appendix A, together with the meaning of the less obvious ones.

## Getting started

### Starting TRIK BASIC

```
LOAD "FULL",8
RUN
```

The screen shows the number of free BASIC bytes. The new commands are now available, both in programs and in direct mode. Try this:

```basic
10 VM 4:TINT 0,6:TINT 1,1:SCLR
20 OVAL 160,100,60,0,1
30 PINT 160,100,1
40 TWAIT 3:VM 0
```

It draws a filled white circle on a blue background, waits three seconds, and returns to text.

### Saving programs

| You want | Command | How to load it |
|---|---|---|
| Program with TRIK BASIC inside | `BSAVE "NAME",8` | `LOAD "NAME",8` and `RUN` |
| The same, but it starts by itself | `ASAVE "NAME",8` | `LOAD "NAME",8,1` |
| Only the BASIC program | `SAVE "NAME",8` | Start TRIK BASIC first, then `LOAD "NAME",8` |

Use the first form while you are working, because the program can still be changed after loading. Use device 1 instead of 8 for tape.

### Saving without BSAVE

If you left out BSAVE when choosing commands, you can still save your program together with TRIK BASIC. Type this in direct mode, in one line:

```
POKE 44,8:SAVE "PROGRAM",8:RUN
```

POKE moves the beginning of BASIC back to 2049, where TRIK BASIC starts, so the ordinary SAVE saves both. RUN starts TRIK BASIC again and returns the right beginning, and then your program starts too. The file is the same as with BSAVE: use `LOAD "PROGRAM",8` and `RUN`.

If SAVE stops with an error, RUN is not executed. Type RUN yourself before you do anything else. Do not list or change the program while address 44 contains 8.

### Rules for writing programs

- Parameters can be any expressions. Coordinates and colors are rounded down to whole numbers.
- A value outside the permitted range causes ILLEGAL QUANTITY ERROR.
- Functions need parentheses, for example `PGET(10,20)`.
- New commands can be used immediately after THEN.
- Variable names cannot begin with AT, DO or VM.
- Put a space between X and OR, because XOR is a function: `IF X OR Y`.
- Put a space between M and TO, because MTO is a command: `FOR I=M TO N`.

### Notation

Each command is shown with its parameters in lower case, for example **PON x,y,c**. Functions are shown with parentheses. "Logical color" means a number from 0 to 3, which TINT connects with one of the 16 colors of the Commodore 64.

## Screen modes and colors

### VM n

Selects the video mode.

| n | Mode | Screen memory |
|---|---|---|
| 0 | Text, characters from ROM | 1024 |
| 1 | Text, characters that can be redefined with CDEF | 52224 |
| 2 | Multicolor text, characters that can be redefined | 52224 |
| 3 | Text with extended background colors | 52224 |
| 4 | Graphics, 320x200, 2 colors in each 8x8 square | 57344 |
| 5 | Graphics, 160x200, 4 colors in each 8x8 square | 57344 |

VM does not clear the screen, so use SCLR when you enter a mode for the first time. Modes 1 to 3 share memory at 52224 with the colors of modes 4 and 5. If you switch between these two groups, the old contents are lost.

In mode 5, coordinates are still from 0 to 319. Two neighboring values of x mean the same pixel.

### TINT l,p

Gives the physical color p (0 to 15) to the logical color l.

| l | Text modes | Mode 4 | Mode 5 |
|---|---|---|---|
| 0 | Background | Background | Background |
| 1 | Text color | Drawing color | Color 1 |
| 2 | Text color | Drawing color | Color 2 |
| 3 | Text color | Drawing color | Color 3 |

Larger values of l select special colors in any mode:

| l | Meaning |
|---|---|
| 4 | Border |
| 5 | Background |
| 6, 7, 8 | Additional background colors for modes 2 and 3 |
| 9, 10 | Colors shared by all multicolor sprites |
| 11 | Color of sprite 0 |

In modes 4 and 5, TINT does not change what is already on the screen. It is used by SCLR and by everything drawn afterwards. The exception is color 0 in mode 5, which changes immediately. The Commodore 64 keeps colors for a whole 8x8 square, so drawing with a new color also recolors older pixels in the same square.

Physical colors are: 0 black, 1 white, 2 red, 3 cyan, 4 purple, 5 green, 6 blue, 7 yellow, 8 orange, 9 brown, 10 pink, 11 dark gray, 12 gray, 13 light green, 14 light blue, 15 light gray.

### BOR n

Sets the border color, 0 to 15.

### SCLR

Clears the screen in the current mode. In modes 4 and 5 it also sets the colors selected with TINT.

### RINT r,m

Splits the screen into two parts. Text rows above r (1 to 24) use the mode selected with VM. Row r and everything below it use mode m. This example has graphics above and text below:

```basic
10 VM 4:TINT 0,6:TINT 1,1:SCLR:PRINT CHR$(147)
20 RINT 15,0:LINT 0,0,319,119,1
30 AT 0,16:PRINT "THIS IS TEXT"
40 TWAIT 3:RINT 0:VM 0
```

**RINT 0** removes the split. Some advice:

- Combine graphics with mode 0. Modes 1 to 3 use the same memory as the graphics colors.
- VM changes the upper part while the split is active. FONT changes both parts.
- PRINT writes to the whole text screen. Use AT to stay in the visible part.
- SDEF prepares sprites for the upper part. In a lower part with mode 0, the shape is taken from the pointers at 2040 to 2047.
- Two or more sprites that cross the split line disturb the first row below it.
- Use RINT 0 before any work with tape.

### FONT c

Selects uppercase letters and graphics (0) or lowercase and uppercase letters (1). VM returns to 0.

### CDEF c,n1,n2,n3,n4,n5,n6,n7,n8

Defines the shape of the character with screen code c. The numbers n1 to n8 are its rows from top to bottom. The new shape is visible in modes 1 to 3 and in text printed with GPRINT. In mode 0 the characters come from ROM.

```basic
10 VM 1:SCLR
20 CDEF 11,28,28,8,127,28,28,20,54
30 FOR I=0 TO 38
40 AT I,10:PRINT " K":TWAIT .1
50 NEXT
60 VM 0
```

The letter K (screen code 11) becomes a little man who walks across the screen.

To design your own character, draw it on 8x8 squares and write each row as a binary number: 1 is a pixel in the text color, and 0 is the background. The eight positions are worth 128, 64, 32, 16, 8, 4, 2 and 1. Add the values of the positions with 1. These are the rows of the little man:

| Row | Binary | Calculation | Number |
|---|---|---|---|
| n1 | `00011100` | 16+8+4 | 28 |
| n2 | `00011100` | 16+8+4 | 28 |
| n3 | `00001000` | 8 | 8 |
| n4 | `01111111` | 64+32+16+8+4+2+1 | 127 |
| n5 | `00011100` | 16+8+4 | 28 |
| n6 | `00011100` | 16+8+4 | 28 |
| n7 | `00010100` | 16+4 | 20 |
| n8 | `00110110` | 32+16+4+2 | 54 |

The computer can also do the calculation, so that the picture stays visible in the program:

```basic
10 VM 1:SCLR
20 FOR I=0 TO 7:READ A$:N(I)=0
30 FOR J=1 TO 8:N(I)=2*N(I)-(MID$(A$,J,1)="1"):NEXT J,I
40 CDEF 11,N(0),N(1),N(2),N(3),N(4),N(5),N(6),N(7)
50 AT 19,10:PRINT "K":TWAIT 3:VM 0
60 DATA 00011100
61 DATA 00011100
62 DATA 00001000
63 DATA 01111111
64 DATA 00011100
65 DATA 00011100
66 DATA 00010100
67 DATA 00110110
```

This is slower than ready numbers, so add `PRINT N(I)` while you design, and use the printed numbers in the final program. Sprites are described in the same way, with three numbers in each of 21 rows.

## Text screen

### AT x,y

Moves the cursor to column x (0 to 39) and row y (0 to 24).

```basic
AT 10,8:PRINT "HELLO WORLD"
```

### CGET(x,y)

Gives the screen code of the character at column x, row y.

### SASC(n) and VASC(n)

SASC converts an ASCII code to a screen code, and VASC does the opposite.

```basic
PRINT SASC(65);VASC(1)
```

```output
1 65
```

### MTO x1,y1,x2,y2,d

Scrolls a window by one character, together with its colors. The corners of the window are x1,y1 (top left) and x2,y2 (bottom right).

| d | Direction |
|---|---|
| 0 | Up |
| 1 | Down |
| 2 | Left |
| 3 | Right |

The empty row or column is filled with spaces in the current text color. Add 4 to d, and whatever leaves the window returns on the opposite side. No additional memory is needed. This makes a moving headline:

```basic
10 PRINT CHR$(147):AT 5,3:PRINT "TRIK BASIC IS HERE"
20 FOR I=1 TO 60
30 MTO 5,3,34,3,6:TWAIT .1
40 NEXT
```

The whole screen can be scrolled about 11 times in a second, and a window of 20x10 characters about 33 times.

### WINPUT x1,y1,x2,y2,m,a

Copies a window between the screen and memory, or fills it.

| m | Action |
|---|---|
| 0 | Store characters to memory at address a |
| 1 | Bring characters back from address a |
| 2 | Store colors |
| 3 | Bring colors back |
| 5 | Fill the window with screen code a |
| 7 | Fill the window with color a |

One byte is needed for each character. This example opens a window over the text, and then restores what was there:

```basic
10 PRINT CHR$(147):FOR I=1 TO 200:PRINT "TEXT ";:NEXT
20 WINPUT 10,5,29,12,0,49152
30 WINPUT 10,5,29,12,5,160
40 AT 14,8:PRINT "PLEASE WAIT":TWAIT 2
50 WINPUT 10,5,29,12,1,49152
```

WINPUT can also use the RAM under the BASIC ROM, from 40960 to 49151. It takes no BASIC memory, and there is enough space for eight full screens of characters, or four with their colors. This example saves the whole screen with its colors, and brings it back:

```basic
10 PRINT CHR$(147):FOR I=1 TO 200:PRINT "TEXT ";:NEXT
20 WINPUT 0,0,39,24,0,47152:WINPUT 0,0,39,24,2,48152
30 PRINT CHR$(147);"ANOTHER SCREEN":TWAIT 2
40 WINPUT 0,0,39,24,1,47152:WINPUT 0,0,39,24,3,48152
```

**Warning:** ZLET uses the same memory. Element n takes five bytes from address 40960+5×n. ZLET fills the memory from the bottom, so put the pictures at the top. The example takes the last 2000 bytes, and elements 0 to 1237 are still safe. WINPUT does not check this, and a picture written over the array destroys the numbers without any message.

PEEK cannot see this memory, because it reads the BASIC ROM. BSAVE does not save it.

### FINT n

FINT 1 starts flashing of all characters whose color is 8 or higher. FINT 0 stops it. The program continues normally while the characters flash.

## Graphics

All commands in this chapter are for modes 4 and 5. The point 0,0 is in the upper left corner and 319,199 in the lower right. The last parameter c is the logical color: 0 erases, 1 draws in mode 4, and 1 to 3 draw in mode 5.

### PON x,y,c

Draws one pixel.

```basic
10 VM 4:TINT 0,0:TINT 1,5:SCLR
20 FOR X=0 TO 319:PON X,100+80*SIN(X/20),1:NEXT
30 TWAIT 2:VM 0
```

### PGET(x,y)

Gives the logical color of a pixel.

### LINT x1,y1,x2,y2,c

Draws a line. An optional sixth parameter t (0 to 255) is a pattern: its bits tell which pixels are drawn. For example, 170 gives a dotted line and 240 a dashed one.

```basic
10 VM 4:SCLR
20 LINT 0,0,319,199,1
30 LINT 0,199,319,0,1,240
40 TWAIT 2:VM 0
```

### OVAL x,y,r,e,c

Draws a circle or an ellipse with the center at x,y. The radius r is from 0 to 99. The shape e is 0 for a circle, 1 for a wide ellipse, and 2 for a narrow ellipse. The parts outside the screen are not drawn.

### PINT x,y,c

Paints the area around the point x,y. The area consists of all connected pixels that have the same color as that point, so any other color is a border.

```basic
10 VM 5:TINT 0,0:TINT 1,2:TINT 2,5:TINT 3,7:SCLR
20 OVAL 160,100,80,0,1:OVAL 160,100,30,0,1
30 PINT 100,100,2:PINT 160,100,3
40 TWAIT 3:VM 0
```

Painting the whole screen takes about 7 seconds. PINT temporarily uses free BASIC memory. If there is not enough, it stops with OUT OF MEMORY ERROR, and the picture stays partially painted. The STOP key does not interrupt it.

### QSQR x,y,w,h,p

Fills a rectangle quickly with a pattern. The position x and the width w (up to 255) are rounded down to a multiple of 8, and h is the height. The low byte of p is the pattern of 8 pixels. The high byte tells which pixels change in every other row.

| p | Result in mode 4 |
|---|---|
| 0 | Erased area |
| 255 | Full area |
| 170 | Vertical lines |
| 65450 | Fine checkered pattern (170+256*255) |

```basic
10 VM 4:SCLR
20 QSQR 0,0,80,100,255:QSQR 80,0,80,100,170
30 QSQR 160,0,80,100,65450
40 TWAIT 2:VM 0
```

### GPRINT x,y,a$

Prints text on the graphics screen. The position is rounded down to an 8x8 square, and text beyond the right edge is not printed. GPRINT uses the characters defined with CDEF.

```basic
10 VM 4:SCLR
20 GPRINT 80,96,"SCORE:"+STR$(1250)
30 TWAIT 2:VM 0
```

## Sprites

### SDEF s,a,c,w

Defines sprite s (0 to 7). The address a of its 63 bytes must be divisible by 64. The color c is 0 to 15. The style w is the sum of: 1 double width, 2 double height, 4 multicolor.

The address must be in the memory that the video chip can see:

| Mode | Suggested addresses |
|---|---|
| 0 | 832, 896, 960 |
| 1 to 5 | 49152, 49216, ... 52160 |

Use SDEF after VM, because each group of modes has its own sprite pointers.

### SPOS s,x,y,z

Moves sprite s to x (0 to 511), y (0 to 255). The upper left corner of the visible screen is 24,50. The value z is the sum of: 1 visible, 2 behind the background picture.

```basic
10 VM 4:TINT 0,0:SCLR
20 FOR I=49152 TO 49214:POKE I,170:NEXT
30 SDEF 0,49152,7,3
40 FOR X=0 TO 340 STEP 2:SPOS 0,X,120,1:NEXT
50 SPOS 0,0,0,0:VM 0
```

### XPOS(s) and YPOS(s)

Give the current coordinates of sprite s.

### SCLOSE(m,n)

Gives -1 if sprites m and n (0 to 7) touch each other, otherwise 0. If m is 8, it checks whether sprite n touches the background picture. With more than two sprites on the screen, the result is also -1 if m and n touch some other sprites at the same time, because the video chip does not tell which pairs collided. The function waits for two complete frames, so that the result is always fresh.

```basic
10 FOR I=832 TO 894:POKE I,255:NEXT
20 SDEF 0,832,7,0:SDEF 1,832,2,0
30 SPOS 0,100,100,1:SPOS 1,110,110,1
40 IF SCLOSE(0,1) THEN PRINT "CRASH"
50 SPOS 0,0,0,0:SPOS 1,0,0,0
```

## Keyboard and joystick

### JPOS(n)

Reads the joystick in port 2 (n=0) or in port 1 (n=1). The result is the sum of: 1 up, 2 down, 4 left, 8 right, 16 fire.

```
10 J=JPOS(0):IF J AND 16 THEN PRINT "FIRE"
20 IF J AND 4 THEN X=X-1
30 IF J AND 8 THEN X=X+1
40 GOTO 10
```

### KIF(n)

Gives -1 while the key with code n is pressed, otherwise 0. It can recognize several keys pressed together. These are the codes of all keys:

| Key | n | Key | n | Key | n | Key | n |
|---|---|---|---|---|---|---|---|
| A | 10 | Q | 62 | 6 | 19 | : | 45 |
| B | 28 | R | 17 | 7 | 24 | @ | 46 |
| C | 20 | S | 13 | 8 | 27 | , | 47 |
| D | 18 | T | 22 | 9 | 32 | £ | 48 |
| E | 14 | U | 30 | INST/DEL | 0 | * | 49 |
| F | 21 | V | 31 | RETURN | 1 | ; | 50 |
| G | 26 | W | 9 | CRSR left/right | 2 | CLR/HOME | 51 |
| H | 29 | X | 23 | F7/F8 | 3 | Right SHIFT | 52 |
| I | 33 | Y | 25 | F1/F2 | 4 | = | 53 |
| J | 34 | Z | 12 | F3/F4 | 5 | ↑ (arrow up) | 54 |
| K | 37 | 0 | 35 | F5/F6 | 6 | / | 55 |
| L | 42 | 1 | 56 | CRSR up/down | 7 | ← (arrow left) | 57 |
| M | 36 | 2 | 59 | Left SHIFT | 15 | Commodore | 58 |
| N | 39 | 3 | 8 | + | 40 | SPACE | 60 |
| O | 38 | 4 | 11 | - | 43 | CTRL | 61 |
| P | 41 | 5 | 16 | . | 44 | RUN/STOP | 63 |

The codes are the same as in PEEK(197), but KIF also recognizes SHIFT, CTRL and the Commodore key. SHIFT LOCK is the same as left SHIFT. The RESTORE key cannot be read, and RUN/STOP still stops the program.

```
10 IF KIF(10) THEN PRINT "A"
20 IF KIF(15) OR KIF(52) THEN PRINT "SHIFT"
30 IF NOT KIF(60) THEN 10
```

The program ends when you press the space bar.

### LINPUT v$

Works like INPUT, but accepts a whole line, including commas and colons. It does not print a question mark. It can be used only in a program.

## Sound

The volume is already set to maximum when TRIK BASIC starts, so this is enough to hear a tone:

```basic
WFREQ 1,440:TWAIT 1:WSTOP 1
```

### WFREQ c,f

Starts a tone on channel c (1 to 3). The frequency f is in hertz, up to 3848. It is exact for European (PAL) computers.

### WSTOP c

Ends the tone on channel c. It fades according to the release value in WFORM.

### WFORM c,a,d,s,r,p,w

Selects the sound of channel c. It is used by the next WFREQ.

| Parameter | Meaning |
|---|---|
| a, d, r | Attack, decay and release times, 0 to 15 |
| s | Sustain level, 0 to 15 |
| p | Pulse width, 0 to 4095. It matters only for w=2, and 2048 is symmetrical |
| w | Waveform: 0 triangle, 1 sawtooth, 2 pulse, 3 noise, 4 ring modulation |

The times are:

| Value | Attack | Decay, release | Value | Attack | Decay, release |
|---|---|---|---|---|---|
| 0 | 2 ms | 6 ms | 8 | 100 ms | 300 ms |
| 1 | 8 ms | 24 ms | 9 | 250 ms | 750 ms |
| 2 | 16 ms | 48 ms | 10 | 500 ms | 1.5 s |
| 3 | 24 ms | 72 ms | 11 | 800 ms | 2.4 s |
| 4 | 38 ms | 114 ms | 12 | 1 s | 3 s |
| 5 | 56 ms | 168 ms | 13 | 3 s | 9 s |
| 6 | 68 ms | 204 ms | 14 | 5 s | 15 s |
| 7 | 80 ms | 240 ms | 15 | 8 s | 24 s |

```basic
10 WCLR:WVAL 15
20 FOR I=1 TO 3:WFORM I,0,9,0,9,2048,2:NEXT
30 WFREQ 1,262:WFREQ 2,330:WFREQ 3,392
40 TWAIT 1:WCLR
```

### WVAL n

Sets the volume, 0 to 15. It also changes the sustain level of all channels to the same value, so use it before WFORM.

### WCLR

Resets the sound chip and silences everything. The volume becomes 0, so WVAL is needed before the next tone.

### MINT a

Plays music from memory at address a while the program continues. MINT 0 disables the music. The tune is a list of steps, and each step contains:

1. The number of sound chip registers to change
2. For each of them, the register number (0 to 24) and its new value
3. The duration in sixtieths of a second

Instead of a new step, 0 ends the music and 255 plays it again from the beginning.

```basic
10 FOR I=49152 TO 49176:READ A:POKE I,A:NEXT
20 DATA 6, 5,9, 6,0, 0,68, 1,29, 4,16, 4,17, 30
30 DATA 4, 0,218, 1,43, 4,16, 4,17, 30, 255
40 MINT 49152
50 PRINT "I CAN STILL WORK":TWAIT 4
60 MINT 0:WCLR
```

## Timers

There are four timers, numbered 0 to 3. TWAIT uses timer 0, and TGOSUB uses timer 1. The longest time is about 18 minutes.

### TWAIT n

Waits n seconds. Fractions are permitted, for example `TWAIT .5`.

### TRUN t,n

Starts timer t, which will expire after n seconds.

### TEXP(t)

Gives -1 if timer t has expired, otherwise 0.

```basic
10 TRUN 2,1.5
20 N=N+1:IF TEXP(2)=0 THEN 20
30 PRINT "TIME IS UP"
```

### TGOSUB n and TRETURN

TGOSUB calls the subroutine at line n when timer 1 expires. Meanwhile, the program does something else. The subroutine must end with TRETURN, not with RETURN. It is called only once, so repeat TRUN and TGOSUB in the subroutine if you need it regularly:

```basic
10 TRUN 1,1:TGOSUB 100
20 FOR I=1 TO 3000:NEXT:PRINT "END":END
100 S=S+1:PRINT "SECOND";S
110 TRUN 1,1:TGOSUB 100:TRETURN
```

## Program flow

### IIF e and ECONT

IF with an "else" part, all in one line. If the condition e is true, the part up to ECONT is executed, otherwise the part after it.

```basic
10 FOR A=1 TO 4
20 IIF A/2=INT(A/2):PRINT A;"EVEN":ECONT:PRINT A;"ODD"
30 NEXT
```

```output
1 ODD
2 EVEN
3 ODD
4 EVEN
```

### DO and DEND e

Repeats a part of the program until the condition e becomes true. The part is executed at least once. Loops can be nested.

```basic
10 I=1
20 DO:PRINT I;:I=I*2:DEND I>100
```

```output
1 2 4 8 16 32 64
```

### NGOTO n, NGOSUB n, NRESTORE n

Work like GOTO, GOSUB and RESTORE, but n can be any expression. NRESTORE selects the line from which the next READ takes data.

```basic
10 FOR I=1 TO 2:NGOSUB 100*I:NEXT
20 NRESTORE 300+10:READ A$:PRINT A$:END
100 PRINT "FIRST":RETURN
200 PRINT "SECOND":RETURN
300 DATA "NOT THIS"
310 DATA "THIS ONE"
```

### LABS and LDEF v

These commands replace line numbers with names. LDEF must be the first command in its line, and it marks the line with variable v. LABS, used once at the beginning, finds all LDEF commands and puts their line numbers into the variables.

```basic
10 LABS
20 NGOSUB HELLO:END
30 LDEF HELLO:PRINT "NO LINE NUMBERS HERE"
40 RETURN
```

As always in Commodore BASIC, only the first two letters of a variable name are important.

### RGOTO n

If an error happens later, the program continues from line n instead of stopping. It works for one error, so repeat RGOTO if you want to catch the next one. The error also ends all active loops and subroutines.

### RGET(n)

After an error caught by RGOTO, RGET(0) gives the number of the line where it happened, and RGET(1) gives the error code.

```basic
10 RGOTO 100
20 PRINT 1/0
100 PRINT "ERROR";RGET(1);"IN LINE";RGET(0)
```

```output
ERROR 20 IN LINE 20
```

| Code | Error | Code | Error |
|---|---|---|---|
| 4 | File not found | 16 | Out of memory |
| 5 | Device not present | 18 | Bad subscript |
| 10 | Next without for | 20 | Division by zero |
| 11 | Syntax | 22 | Type mismatch |
| 13 | Out of data | 23 | String too long |
| 14 | Illegal quantity | 28 | Verify |
| 15 | Overflow | 29 | Load |

### KCMD n,x$

Executes the text in x$ as if it were typed on the keyboard, and then continues the program from line n. The text can have up to 80 characters. If x$ is empty, KCMD only jumps to line n.

```basic
10 A$="PRINT 6*7"
20 KCMD 40,A$
30 PRINT "THIS IS SKIPPED"
40 PRINT "DONE"
```

The program continues from line n even if the command causes an error, but the message is printed. Use RGOTO before KCMD to catch the error instead. BASIC also prints READY. after each command.

KCMD ends all active FOR loops and subroutines, so do not use it between FOR and NEXT, or before RETURN. An empty x$ does not have this effect.

**Warning:** if the command changes the program, BASIC deletes all variables. This happens when the text begins with a line number, and also with DLET. Save the values you still need with POKE or ZLET before KCMD, and read them back later:

```basic
10 A=5:POKE 828,A:ZLET 0,A/8
20 KCMD 30,"60 DEF FNF(X)=X*X+1"
30 PRINT "A IS";A
40 A=PEEK(828):B=ZVAL(0):PRINT "A IS";A;"B IS";B
60 REM THIS LINE WILL BE REPLACED
70 PRINT FNF(A)
```

```output
A IS 0
A IS 5 B IS .625
 26
```

POKE is enough for whole numbers from 0 to 255, and addresses 828 to 1019 are free if you do not use tape or sprites in mode 0. ZLET can store any number. Commands that only calculate or print, such as `Y=SIN(X)`, keep the variables.

## Strings and mathematics

### APOS(c$,x$)

Gives the position of c$ inside x$, or 0 if it is not there.

```basic
PRINT APOS("BASIC","TRIK BASIC")
```

```output
6
```

### MSTR$(m$,n)

Makes a string from n repetitions of the first character of m$.

```basic
PRINT MSTR$("*",10)
```

```output
**********
```

### SLET x$,p,y$

Replaces the part of variable x$ that begins at position p with y$. The length of x$ does not change. If y$ does not fit, STRING TOO LONG ERROR is reported.

```basic
A$="HELLO WORLD":SLET A$,7,"THERE":PRINT A$
```

```output
HELLO THERE
```

### ACOS(x) and ASIN(x)

Arc cosine and arc sine, in radians. The parameter must be from -1 to 1.

### HEXP(x$)

Converts a hexadecimal number to a decimal one.

```basic
PRINT HEXP("C000")
```

```output
49152
```

### XOR(a,b)

Exclusive OR of two numbers from 0 to 65535.

```basic
PRINT XOR(5,15)
```

```output
10
```

## Disk and tape

The device number d is 1 for tape and 8 for the first disk drive.

### BSAVE x$,d

Saves the program together with TRIK BASIC.

### BSAVE x$,d,a,e

Saves memory from address a to e. The byte at address e is not included.

```
BSAVE "PICTURE",8,57344,65344
```

### ASAVE x$,d

Saves the program with TRIK BASIC, so that it starts by itself after `LOAD "NAME",8,1`.

### BLOAD x$,d,a

Loads a file to address a.

### BVERIFY x$,d,a

Compares a file with memory at address a. If they are different, VERIFY ERROR is reported.

### DLIST

Shows the directory of the disk in drive 8. The program in memory is not lost.

### SEND x$

Sends a command to disk drive 8.

```
SEND "S0:OLDFILE"
SEND "R0:NEWNAME=OLDNAME"
```

The first example deletes a file, and the second one renames it.

## Memory

### DPOKE a,b and DPEEK(a)

Work like POKE and PEEK, but with 16-bit values from 0 to 65535.

```basic
DPOKE 49152,1000:PRINT DPEEK(49152)
```

```output
1000
```

### MPOKE d,s,m,c

Copies c bytes from address s to address d, or fills memory.

| m | Action |
|---|---|
| 0 | Copy, from the first byte to the last |
| 1 | Copy from the last byte to the first. Here d and s are the addresses of the last bytes |
| 2 | Fill c bytes from address d with the value s |
| 3 | The same as 2, but going down from address d |

Use m=1 when the areas overlap and the destination is higher. This example fills the first row of the screen with stars:

```basic
PRINT CHR$(147):MPOKE 1024,42,2,40
```

To read RAM hidden under ROM, or the character ROM, add 4 and one of these values to m:

| Add | 40960-49151 | 53248-57343 | 57344-65535 |
|---|---|---|---|
| 0 | RAM | RAM | RAM |
| 8 | RAM | Character ROM | RAM |
| 16 | RAM | Character ROM | KERNAL ROM |
| 24 | BASIC ROM | Character ROM | KERNAL ROM |
| 40 | RAM | Input/output | RAM |
| 48 | RAM | Input/output | KERNAL ROM |
| 56 | BASIC ROM | Input/output | KERNAL ROM |

### ZLET n,x and ZVAL(n)

An array of 1638 numbers (n from 0 to 1637) in the RAM under the BASIC ROM. It does not take any BASIC memory. ZLET stores the number x, and ZVAL reads it. The array is not cleared by RUN, and its initial contents are random.

```basic
10 FOR I=0 TO 100:ZLET I,I*I:NEXT
20 PRINT ZVAL(12)
```

```output
144
```

### TCLR a

Sets the end of BASIC memory to address a, and clears variables. Memory from a to 40959 is then safe for your data. `TCLR 40960` returns the initial value.

### VPOS(v)

Gives the address of variable v. For strings, this is the address of three bytes: the length, and the address of the text.

### LPOS(l)

Gives the memory address of program line l.

### ANEW s,a and UCMD

For adding your own machine language command. ANEW moves the beginning of BASIC to address s, which must be divisible by 256 and not lower than the present one. The memory before s is then free for your routines, and it is saved together with the program by BSAVE. The program in memory is erased.

The address a is your routine. It is called by UCMD followed by any one character, and that character is in the accumulator. The routine ends with RTS.

```basic
10 FOR I=49152 TO 49155:READ A:POKE I,A:NEXT
20 DATA 238,32,208,96
30 ANEW 8192,49152
RUN
UCMD!
```

After this, each `UCMD!` changes the border color.

### Keeping data with ANEW

Programs with many sprites usually READ their shapes from DATA lines. This is slow, and the shapes take memory twice. With ANEW the shapes can stay in memory before the BASIC program, and they are loaded together with it.

If you already have a program, save it with the ordinary SAVE, because ANEW erases it. Then reserve the memory, and fill it with a short program that you need only once:

```basic
ANEW 8448,43847
10 FOR I=8192 TO 8254:READ A:POKE I,A:NEXT
20 DATA 0,255,0,3,255,192,15,255,240,31,255,248,63,255,252,63
30 DATA 255,252,127,255,254,127,255,254,255,255,255,255,255,255,255,255
40 DATA 255,255,255,255,255,255,255,127,255,254,127,255,254,63,255,252
50 DATA 63,255,252,31,255,248,15,255,240,3,255,192,0,255,0
RUN
```

BASIC now begins at 8448, and the memory from 8192 to 8447 has space for four sprites. The address 43847 means that you do not need your own UCMD. If the data are already on disk, use BLOAD instead of this program, for example `BLOAD "SPRITES",8,8192`.

Now type NEW, or LOAD the program saved before. The data stay in memory. The program uses them immediately, without READ:

```basic
NEW
10 SDEF 0,8192,7,0
20 FOR X=24 TO 320 STEP 2:SPOS 0,X,120,1:NEXT
30 SPOS 0,0,0,0
RUN
BSAVE "BALL",8
```

BSAVE, ASAVE and the method from "Saving without BSAVE" save the data too. The ordinary SAVE saves only the BASIC program.

- In mode 0 sprites can be anywhere from 8192 to 16383, but not from 4096 to 8191, because there the video chip sees the character ROM.
- In modes 1 to 5 the video chip cannot see this memory. Copy the shapes first, which is still much faster than READ: `MPOKE 49152,8192,0,63`.
- Character shapes, music and tables can be kept in the same way.

## Editing programs

### DLET a and DLET a,b

Deletes line a, or all lines from a to b. The variables are cleared, and the program stops. If a program has to delete its own lines and continue, use `KCMD n,"DLET a,b"`.

### OLIST n,s

Renumbers the program. The first line becomes n, and the step is s. Line numbers after GOTO, GOSUB and THEN are **not** changed. OLIST shows the old and new number of each line, and puts a star next to the lines that contain a jump, so you can correct them.

### UNEW

Restores the program after an accidental NEW. Use it before you type any new line.

## Example: function plotter

This program uses many commands together. Type a function in the lower part of the screen, and the upper part draws its graph. A small ball (a sprite) follows the drawing.

```basic plot
10 REM *** FUNCTION PLOTTER ***
20 VM 4:TINT 0,6:TINT 1,1:BOR 6:SCLR
30 PRINT CHR$(147):RINT 13,0
40 FOR I=49152 TO 49214:POKE I,0:NEXT
50 FOR I=0 TO 4:READ A:POKE 49152+I*3,A:NEXT
60 DATA 112,248,248,248,112
70 SDEF 0,49152,7,0:AT 0,14
80 POKE 646,1:PRINT "TYPE A FUNCTION OF X, OR END. EXAMPLE:"
90 PRINT "Y=SIN(X)*COS(X)+ASIN(X)"
100 LINPUT F$:IF F$="END" THEN 300
110 P=APOS("=",F$):F$="Y="+MID$(F$,P+1)
120 SCLR:LINT 0,50,319,50,1:LINT 160,0,160,99,1
130 S=0:POKE 646,6
140 X=(S-160)/40:AT 0,20:RGOTO 200:KCMD 150,F$
150 V=50-Y*25:IF V<0 OR V>99 THEN 170
160 PON S,V,1:SPOS 0,S+22,V+48,1
170 S=S+2:IF S<320 THEN 140
180 SPOS 0,0,0,0:AT 0,14:GOTO 80
200 E=RGET(1):IF E=14 OR E=15 OR E=20 THEN 170
210 AT 0,17:POKE 646,1:PRINT "ERROR";E;"IN THE FUNCTION"
220 AT 0,14:GOTO 80
300 RINT 0:VM 0:PRINT CHR$(147);"BYE"
```

![The plotter drawing SIN(X*3)/X](plotter.png)

How it works:

- **RINT** (line 30) keeps graphics in the upper 13 rows and text below them.
- **LINPUT** (line 100) reads the whole function.
- **APOS** (line 110) finds the equals sign, so that only the part after it is used. If there is no equals sign, APOS gives 0, and the whole text is taken. Both `Y=SIN(X)` and `SIN(X)` are therefore correct.
- **KCMD** (line 140) calculates the function for the current X and continues from line 150.
- **RGOTO** (line 140) catches errors. The function in the example does not exist for X below -1 or above 1, because of ASIN. Such points cause ILLEGAL QUANTITY ERROR and are simply skipped in line 200, together with overflow and division by zero. Any other error, such as a typing mistake, is shown to the user.
- **SPOS** (line 160) moves the ball.
- Line 130 sets the text color to the background color, so that READY. printed after each KCMD is not visible.

There is no FOR loop here, because KCMD, and also an error caught by RGOTO, ends all active loops.

## Building your own version

Commands you do not need only take memory. You can remove them and get more room for BASIC programs. There are three ways to do this, and all three give the same result.

### On the Commodore 64

Load and run select.prg. All commands are selected at the beginning. Highlighted names are included.

![Selecting commands on the C64](select.png)

| Key | Action |
|---|---|
| Cursor keys | Move |
| SPACE | Include or remove the command |
| A, N | Include all commands, or none |
| S | Save to drive 8. Type a name and press RETURN |
| Q | Quit |

The bottom of the screen shows the size of the file and the free memory. An existing file is never replaced, so choose a new name. Load and run the saved file like the complete TRIK BASIC.

### On a PC

Use select.exe with the name of the new file and the commands you want, or with ALL and a minus sign in front of the commands you do not want:

```
select small.prg AT LINPUT TWAIT
select mostly.prg ALL -MINT -RINT -PINT
```

Without parameters it lists all names.

### From the source

You need the file trik.s and the cc65 package. The table with `defcom` lines at the beginning of trik.s lists all commands and functions. To assemble the complete version:

```
ca65 -mm near -t c64 -o trik.o trik.s
ld65 -C c64-asm.cfg -S "$0801" trik.o -o trik.prg
```

To choose commands, you do not have to change trik.s. Write your selection in a separate file, called a model:

1. Copy the table from trik.s, from the line `begintable` to the line `endtable`, including both, to a new file named model4.inc. Any number can be used instead of 4.
2. Delete the `defcom` lines of the commands you do not need. Keep all `firstletter` lines, even when no command is left after them.
3. Put the file in the folder with trik.s, assemble with the number of the model, and link.

The file model3.inc is a ready example. It is the complete version without ASAVE, DO, DEND, DLET, FINT, LABS, LDEF, LPOS, MINT, MTO, NGOSUB, NGOTO, OLIST, PINT, QSQR, RINT, TCLR, TGOSUB, TRETURN, UCMD and WINPUT. The result has 3944 bytes and leaves 35071 bytes for BASIC:

```
ca65 -l trik.lst -D MODEL=3 -mm near -t c64 -o trik.o trik.s
ld65 -C c64-asm.cfg -S "$0801" trik.o -o trik.prg
```

You can keep many models, for example one for games and another for mathematics, and all of them use the same trik.s. The option `-l trik.lst` creates a listing with the addresses, and it can be left out. Without `-D MODEL`, the complete table in trik.s is used.

If you change trik.s, run makeblocks.py and compile select.c again, because the selection programs contain a prepared copy of the code.

### What to expect

Some routines are shared, and they are included only if some selected command uses them. BASIC programs begin at a multiple of 256 bytes. Removing a small command may therefore give no additional memory until the next one is removed.

BSAVE can be left out too. See "Saving without BSAVE".

## Appendix A: names

The first part of the name is a letter, and the second is an existing BASIC keyword.

| Name | Parts | Name | Parts | Name | Parts |
|---|---|---|---|---|---|
| AT | letters | KIF | K + IF | SLET | S + LET |
| ASIN | A + SIN | LINT | L + INT | SASC | S + ASC |
| ACOS | A + COS | LINPUT | L + INPUT | SCLOSE | S + CLOSE |
| APOS | A + POS | LPOS | L + POS | TINT | T + INT |
| ANEW | A + NEW | LABS | L + ABS | TWAIT | T + WAIT |
| ASAVE | A + SAVE | LDEF | L + DEF | TRUN | T + RUN |
| BVERIFY | B + VERIFY | MPOKE | M + POKE | TEXP | T + EXP |
| BLOAD | B + LOAD | MTO | M + TO | TCLR | T + CLR |
| BSAVE | B + SAVE | MSTR$ | M + STR$ | TGOSUB | T + GOSUB |
| BOR | B + OR | MINT | M + INT | TRETURN | T + RETURN |
| CGET | C + GET | NGOTO | N + GOTO | UCMD | U + CMD |
| CDEF | C + DEF | NGOSUB | N + GOSUB | UNEW | U + NEW |
| DPOKE | D + POKE | NRESTORE | N + RESTORE | VPOS | V + POS |
| DPEEK | D + PEEK | OVAL | O + VAL | VASC | V + ASC |
| DLIST | D + LIST | OLIST | O + LIST | VM | letters |
| DO | letters | PON | P + ON | WFORM | W + FOR + M |
| DEND | D + END | PINT | P + INT | WFREQ | W + FRE + Q |
| DLET | D + LET | PGET | P + GET | WVAL | W + VAL |
| ECONT | E + CONT | QSQR | Q + SQR | WSTOP | W + STOP |
| FONT | F + ON + T | RGOTO | R + GOTO | WCLR | W + CLR |
| FINT | F + INT | RGET | R + GET | WINPUT | W + INPUT |
| GPRINT | G + PRINT | RINT | R + INT | XPOS | X + POS |
| HEXP | H + EXP | SCLR | S + CLR | XOR | X + OR |
| IIF | I + IF | SEND | S + END | YPOS | Y + POS |
| JPOS | J + POS | SDEF | S + DEF | ZLET | Z + LET |
| KCMD | K + CMD | SPOS | S + POS | ZVAL | Z + VAL |

FONT, WFORM and WFREQ contain one more letter after the keyword. UCMD is followed by any character.

These names need an explanation:

| Name | Meaning |
|---|---|
| APOS | Alphanumeric POSition |
| DEND | DO loop END |
| FINT | Flash INTerrupt |
| HEXP | HEXadecimal Positive |
| IIF | Inline IF |
| LINT | LINe with Texture |
| MINT | Music INTerrupt |
| OLIST | Order LIST |
| PINT | PaINT |
| PON | Pixel ON |
| QSQR | Quick SQuaRe |
| RINT | Raster INTerrupt |
| WCLR, WFORM, WFREQ, WSTOP, WVAL | W means Wave in all sound commands |
| ZLET | Z LET |
| ZVAL | Z VALue |

## Appendix B: memory map

Addresses are for the complete version.

| Address | Use |
|---|---|
| 832-1023 | Three sprites for mode 0 |
| 1024-2023 | Text screen of mode 0 |
| 2049-7935 | TRIK BASIC |
| 7936-40959 | BASIC program and variables |
| 40960-49151 | Array for ZLET and ZVAL, or pictures stored by WINPUT, under the BASIC ROM |
| 49152-52223 | Free: machine language, sprites for modes 1 to 5, music |
| 52224-53247 | Text screen of modes 1 to 3, or colors of modes 4 and 5 |
| 53248-57343 | Characters for modes 1 to 3 and GPRINT |
| 57344-65343 | Picture for modes 4 and 5 |

## License

Copyright (c) 2026 Samir Ribić. TRIK BASIC is free software under the MIT license, and the full text is in the file LICENSE.

Programs saved with BSAVE or ASAVE contain TRIK BASIC. You may distribute such programs under any conditions, even commercially, and you do not have to include the license or mention TRIK BASIC.
