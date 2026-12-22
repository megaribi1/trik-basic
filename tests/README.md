# Tests

`emu.c` is a small 6502 emulator that types BASIC lines and prints the result. It does not emulate the VIC, the SID, the keyboard or the disk. It only shows what is written to memory and registers.

The C64 ROM files `basic`, `kernal` and `chargen` are not included, because they are not free. They come with the VICE emulator. Copy them to the folder `roms`. All commands are run from this folder, and `full.prg` must be built first.

```
gcc -O2 -w -o emu emu.c
./emu roms/basic roms/kernal roms/chargen ../full.prg tests.txt > tests.out
diff --strip-trailing-cr expected.txt tests.out
```

No differences are expected. `expected.txt` is the output of the version that was checked by hand. Some values are addresses and sizes, so they change when the length of the code changes.

MTO is compared with a model for 160 windows:

```
python mtotest.py gen
./emu roms/basic roms/kernal roms/chargen ../full.prg mto.txt > mto.out
python mtotest.py check mto.out
```

PINT is compared with a model for random pictures. The parameters are the first picture and the limit, and every fourth picture is used, so that four parts can run at the same time:

```
python pinttest.py gen 0 60
./emu roms/basic roms/kernal roms/chargen ../full.prg pint0.txt > pint0.out
python pinttest.py check 0 60
```
