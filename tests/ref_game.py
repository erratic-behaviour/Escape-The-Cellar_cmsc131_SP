#!/usr/bin/env python3
# ============================================================
# ref_game.py - Escape the Cellar: reference model (QUALITY 1)
# Group AssMB | CMSC 131 | Quality lane (Moscoso)
#
# The game rules of CONTRACT A in Python, so the scripted tests
# can be proven before the assembly game is finished. Never part
# of the real build. Reads one number per line from stdin (menu
# choices, and the code at the [CODE] prompt) and prints only
# the CONTRACT B marker lines, each the first line of the game's
# text in data.asm and screens.asm. Exits 0 at end of input.
#
#   python3 tests/ref_game.py < tests/win.input
# ============================================================
import sys

LAMP, CLUE_A, KEY, DOOR_OPEN = 0x01, 0x02, 0x04, 0x08
CLUE_B, GRATE_OPEN, TOKEN = 0x10, 0x20, 0x40
NORMAL, LOCK, EXIT = 0, 1, 2
CLUE_A_VALUE = 5
CLUE_B_VALUE = 3
CODE = (CLUE_A_VALUE << 2) ^ CLUE_B_VALUE

# menu number -> (req, grant, type, danger, ok line, hint line)
TABLE = {
    1: (0, LAMP, NORMAL, 0,
        "[OK] Under the damp straw your hand closes on an old oil lamp.",
        "[HINT] Only damp straw is left. Look around the cellar."),
    2: (LAMP, CLUE_A, NORMAL, 0,
        "[OK] In the lamplight you read deep scratches in the wall:",
        "[HINT] Your fingers find scratches in the stone, but it is"),
    3: (LAMP, KEY, NORMAL, 1,
        "[OK] You work the stone free. The lamp shows an iron trap",
        "[HINT] One stone sticks out of the wall. The gap behind it"),
    4: (KEY, DOOR_OPEN, NORMAL, 0,
        "[OK] The rusty key turns with a screech. The cell door",
        "[HINT] The cell door is locked. Its keyhole is as rusty"),
    5: (DOOR_OPEN, CLUE_B, NORMAL, 0,
        "[OK] A brass plaque in the corridor reads: THE SECOND NUMBER",
        "[HINT] Through the bars you can see a plaque on the corridor"),
    6: (DOOR_OPEN, GRATE_OPEN, NORMAL, 0,
        "[OK] You haul the heavy lever down. Chains rattle inside the",
        "[HINT] A lever sticks out of the corridor wall, beyond the"),
    7: (GRATE_OPEN | CLUE_A | CLUE_B, TOKEN, LOCK, 0,
        "[OK] The lock clicks and the vault door swings open. Inside",
        "[HINT] You cannot work the vault yet. The grate must be up,"),
    8: (TOKEN, 0, EXIT, 1,
        "[OK] The token drops into the slot by the gate, and a bolt",
        "[HINT] The exit gate has an empty slot the size of a coin."),
}


def read():
    """Next line as an int, None if not an int; exit 0 at end of input."""
    line = sys.stdin.readline()
    if not line:
        sys.exit(0)
    try:
        return int(line.strip())
    except ValueError:
        return None


flags = deaths = 0


def die():
    global flags, deaths
    print("[DEAD]")
    deaths += 1
    flags = 0
    print("[RESTART]")


while True:
    print("[MENU]")
    choice = read()
    while choice not in TABLE:
        print("[BAD]")
        choice = read()
    req, grant, kind, danger, ok, hint = TABLE[choice]
    if flags & req == req:
        if kind == LOCK:
            print("[CODE] Enter the vault code:")
            if read() != CODE:
                die()
                continue
        print(ok)
        if kind == EXIT:
            print(f"[WIN] deaths={deaths}")
            sys.exit(0)
        flags |= grant
    elif danger:
        die()
    else:
        print(hint)
