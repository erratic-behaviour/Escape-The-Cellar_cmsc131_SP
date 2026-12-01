# Escape the Cellar
 
A single-player, text-based escape room written in 32-bit x86 NASM assembly.
 
You wake up locked in a dungeon cellar. Use the objects around you in the right order to escape. A wrong move can kill you, and dying resets everything.
 
**Group AssMB** | CMSC 131 Special Topic | University of the Philippines Visayas
Aparicio, Escabarte, Moscoso, Moser, Valentin
 
## Requirements
 
- [NASM](https://www.nasm.us/)
- GCC that can build 32-bit programs (`-m32`)
- Make (`mingw32-make` on Windows, aliased to `make`)
## Build and run
 
```
make          # build
make run      # build and play
make check    # build, run escape.input, compare with escape.expected
make clean    # delete build output
```

## Files
 
| File | Purpose |
|---|---|
| `escape.asm` | Game engine: main loop, menu, game state, restart |
| `game.inc` | Names for flags, places, objects and the object record layout |
| `objects.inc` | Object table (one 16-byte record per object) and its text |
| `escape.input` / `escape.expected` | Scripted test input and its expected output |
| `Makefile`, `driver.c`, `cdecl.h` | Course build files and C driver |
| `asm_io.asm`, `asm_io.inc`, `print_uint.inc` | Course I/O routines (Paul Carter, see `LICENSE`) |
 
## Testing
 
Test scripts end with `0` (quit). If a script runs out of input before that, `read_int` never sees end of input and the game loops forever.