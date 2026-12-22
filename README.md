# TRIK BASIC

Small, optional extensions for Commodore 64 BASIC, by Prof. Dr. Samir Ribić, Sarajevo, Bosnia and Herzegovina.

TRIK BASIC adds 78 commands and functions for graphics, sprites, sound, timers, text windows, error handling and program editing. The complete version takes less than 6 KB and leaves 33023 bytes for BASIC.

- **It is saved together with your program.** The result is one ordinary file that starts with LOAD and RUN on a C64 without TRIK BASIC.
- **Every command is optional.** Leave out what you do not need, on the C64 itself or on a PC, and get the memory back.
- **No new tokens.** Almost every name is a letter followed by an existing BASIC keyword, for example PINT = P + INT, which PaINTs a closed figure.

![A function plotter written in TRIK BASIC](plotter.png)

## Quick start

Download the disk image `trik-basic.d64` from the Releases page. On the C64 or in an emulator:

```
LOAD "FULL",8
RUN
```

Then type:

```basic
10 VM 4:TINT 0,6:TINT 1,1:SCLR
20 OVAL 160,100,60,0,1
30 PINT 160,100,1
40 TWAIT 3:VM 0
```

All commands are described in the [manual](manual.md), which also contains the program from the picture.

## Choosing commands

On the C64, run `select.prg`, mark the commands and save your version. On a PC:

```
select small.prg AT LINPUT TWAIT
select mostly.prg ALL -MINT -RINT -PINT
```

## Building

You need [cc65](https://cc65.github.io/).

```
ca65 -mm near -t c64 -o trik.o trik.s
ld65 -C c64-asm.cfg -S '$0801' trik.o -o full.prg
cl65 -t c64 -O -o select/select.prg select/select.c
gcc -O2 -o select/select select/select.c
```

To build a smaller version, add `-D MODEL=3` to the ca65 line. It uses the table in `model3.inc`, with 57 commands in less than 4 KB. You can write your own model files in the same way.

After every change of `trik.s`, run `python select/makeblocks.py` before you compile `select.c`. It creates `blocks.h`, the prepared copy of the code. `python select/testselect.py select/select` compares the result with the assembler for 407 selections.

## Status

Tested in the VICE emulator (PAL) and with the programs in [tests](tests/README.md). Not yet tested: a real C64, NTSC computers, tape, the joystick, KIF with a pressed key, and how the sound is heard.

## License

[MIT](LICENSE). Additional permission from the author: programs saved with BSAVE or ASAVE contain TRIK BASIC, and you may distribute such programs under any conditions, without including the license or mentioning TRIK BASIC.
