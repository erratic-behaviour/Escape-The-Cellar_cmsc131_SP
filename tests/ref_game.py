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
NORMAL, LOCK, EXIT, DOOR = 0, 1, 2, 3
CLUE_A_VALUE = 5
CLUE_B_VALUE = 3
COMBO_SHIFT = 2
CODE = (CLUE_A_VALUE << COMBO_SHIFT) ^ CLUE_B_VALUE   # keyed in binary on a 5-slot panel
CODE_PROMPT = "[CODE] The panel has only two buttons. One looks like a 1, the other like a 0."
BAD_CODE = "[HINT] Only the 1 and 0 buttons work, and there are only 5 slots."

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
        "[HINT] Am I really going to put my hand inside a dark hole??!"),
    4: (KEY, DOOR_OPEN, DOOR, 0,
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
        "[HINT] The exit gate has an empty slot the size of a coin. Am I"),
}

# menu number -> line printed instead of using the object again once it
# has granted everything it grants (repeat_texts in data.asm)
REPEAT = {
    1: "[HINT] You've already searched the straw bed. Are you okay?",
    2: f"[HINT] Still {CLUE_A_VALUE}. The scratches haven't changed since you last looked.",
    3: "[HINT] The gap behind the stone is empty now. Keep your hand out of it.",
    4: "[HINT] The cell door is already open. You walk through it twice for fun.",
    5: "[HINT] The plaque says what it said before. Brass rarely changes its mind.",
    6: "[HINT] The lever is already down. You tug it anyway. It is very down.",
    7: "[HINT] The vault is empty. You already took the token. Check your pockets.",
}


def read_token(at_eof=()):
    """Next line, stripped; at end of input print at_eof (what the game
    prints on its way back to the main menu, where it stops) and exit 0."""
    line = sys.stdin.readline()
    if not line:
        for text in at_eof:
            print(text)
        sys.exit(0)
    return line.strip()


def read(at_eof=()):
    """Next line as an int, None if not an int."""
    try:
        return int(read_token(at_eof))
    except ValueError:
        return None


def read_code():
    """Prompt until a 1-5 digit binary code is typed; return its value,
    or None when the player types B (a token starting with b) to step back."""
    while True:
        print(CODE_PROMPT)
        token = read_token(("[HINT] No vault code was entered.", "[ACTIONS]"))
        try:
            typed = int(token)
        except ValueError:
            typed = None
            if token[:1] in ("b", "B"):
                return None
        # like binary_code in puzzle.asm: the token as a number, digits 0/1
        if typed is not None and 0 <= typed <= 11111 and set(str(typed)) <= set("01"):
            return int(str(typed), 2)
        print(BAD_CODE)


flags = deaths = 0


def die():
    global flags, deaths
    print("[DEAD]")
    deaths += 1
    flags = 0
    print("[RESTART]")


while True:
    print("[ACTIONS]")
    choice = read()
    while choice not in TABLE:
        print("[BAD]")
        choice = read()
    req, grant, kind, danger, ok, hint = TABLE[choice]
    if grant and flags & grant == grant:
        print(REPEAT[choice])
    elif flags & req == req:
        if kind == LOCK:
            code = read_code()
            if code is None:
                print("[HINT] You step back from the panel. It will still be here.")
                continue
            if code != CODE:
                die()
                continue
        print(ok)
        if kind == DOOR:
            # the dark corridor: 1 lamp (opens the door), 2 feel (dies), 3 back
            print("[DARK] It's dark in here.")
            sub = read(("[ACTIONS]",))
            while sub not in (1, 2, 3):
                print("[BAD]")
                print("[DARK] It's dark in here.")
                sub = read(("[ACTIONS]",))
            if sub == 1:
                print("[OK] You hold up the oil lamp. Its light finds a brass plaque,")
                flags |= grant
            elif sub == 2:
                die()
            else:
                print("[HINT] You step back into the cell and pull the door shut.")
            continue
        if kind == EXIT:
            print(f"[WIN] deaths={deaths}")
            sys.exit(0)
        flags |= grant
    elif danger:
        # the hint is the character's doubt: 1 do it anyway (die), 2 back off
        print(hint)
        sub = read(("[ACTIONS]",))
        while sub not in (1, 2):
            print("[BAD]")
            sub = read(("[ACTIONS]",))
        if sub == 1:
            die()
        else:
            print("[HINT] You back off. Better safe than sorry.")
    else:
        print(hint)
