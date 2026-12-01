# Escape the Cellar
 
A single-player, text-based escape room written in 32-bit x86 NASM assembly.
 
You wake up locked in a dungeon cellar. Use the objects around you in the right order to escape. A wrong move can kill you, and dying resets everything.
 
**Group AssMB** | CMSC 131 Special Topic | University of the Philippines Visayas
Aparicio, Escabarte, Moscoso, Moser, Valentin
 
## Requirements
 
- [NASM](https://www.nasm.us/)
- GCC that can build 32-bit programs (`-m32`)
- Make (`mingw32-make` on Windows, aliased to `make`)
- A POSIX shell and GNU `diff` for `make check` (Git Bash or MSYS2 on Windows)

## Build and run
 
```
make          # build
make run      # build and play
make check    # build, run escape.input, compare with escape.expected
make clean    # delete build output
```

Choices `1` through `6` let you play from searching the bed through opening the vault grate. Enter `0` to quit. The vault panel and exit gate are planned.

## Files
 
| File | Purpose |
|---|---|
| `escape.asm` | Game engine: main loop, menu, game state, restart |
| `game.inc` | Names for flags, places, objects and the object record layout |
| `objects.inc` | Object records, story text, and hints |
| `escape.input` / `escape.expected` | Scripted test input and its expected output |
| `tests/open-grate.input` | Successful route through opening the vault grate |
| [DESIGN.md](DESIGN.md) | Game state, object layout and puzzle dependencies |
| `Makefile`, `driver.c`, `cdecl.h` | Course build files and C driver |
| `asm_io.asm`, `asm_io.inc`, `print_uint.inc` | Course I/O routines (Paul Carter, see `LICENSE`) |
 
## Testing
 
- `escape.input` contains one decimal menu choice per line. End with `0` (quit) so the engine exits before reaching end of input.
- `escape.expected` contains the full stdout transcript, including prompts, echoed choices, blank lines and the final newline.

The current pair exercises all six playable objects, prerequisite hints, out-of-range choices, and a trap that resets progress. Use `make replay` to review the transcript. `make check` compares the transcript with `diff` and fails on a mismatch or a nonzero game exit. It accepts both LF and CRLF line endings.

To replay just the successful route, run `make replay STDIN='< tests/open-grate.input'`. The script uses choices `1` through `6` to open the grate, then enters `0` to quit.
