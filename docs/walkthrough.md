# Escape the Cellar: walkthrough

This guide gives the winning order, the three ways to die, and how to work out the vault code. Menu numbers and clue values come from CONTRACT A.

## Winning order

Type each number at the `>` prompt.

| Step | Menu | Object | Needs | What you get |
| ---: | ---: | --- | --- | --- |
| 1 | `1` | Bed | nothing | the lamp (the cellar is lit) |
| 2 | `2` | Wall markings | lamp | clue A = 5 |
| 3 | `3` | Loose stone | lamp | the rusty key |
| 4 | `4` | Cell door | key | the door opens to the corridor |
| 5 | `5` | Wall plaque | open door | clue B = 3 and the rule |
| 6 | `6` | Lever | open door | the vault grate rises |
| 7 | `7`, then `0110` | Vault panel | open grate, clue A, clue B | the exit token |
| 8 | `8` | Exit gate | token | you escape |

The full input is:

```
1 2 3 4 5 6 7 0110 8
```

Each object checks what you already have, not what you did last, so some steps can swap:

- Steps 2 and 3 can go in either order, because the markings and the stone both need only the lamp.
- Steps 5 and 6 can also go in either order, because the plaque and the lever both need only the open door.

Using an object again after it has worked does nothing. The game prints a short `[HINT]` remark instead, such as "You've already searched the straw bed. Are you okay?"

## The three deaths

Most mistakes only print a hint. These three kill you:

1. **Loose stone before the lamp.** You reach into the dark and a trap snaps shut. Use the bed first.
2. **Exit gate before the token.** The alarm sounds and the guards arrive. Open the vault first.
3. **Wrong vault code.** The trap inside the vault is released. Work out the code below before you type it.

Every death shows a death screen and then restarts the game at the first menu. You lose every item and every solved step, so you start again from step 1. The program does not close, and the death counter keeps counting. The victory screen shows how many deaths it took you to escape.

## The combination lock

The wall markings give **A = 5**. The plaque gives **B = 3** and the rule: XOR it with the first number.

**XOR (`xor`)** compares two numbers bit by bit. A result bit is 1 when the two bits differ and 0 when they match.

```
      0101   (5)
  xor 0011   (3)
      ----
      0110   (6)
```

The panel has only two buttons, 1 and 0, and 4 slots, so you key the result in binary. At the vault panel, choose `7`, then type `0110`. Anything other than 1s and 0s, or more than 4 digits, gets a hint and another try; a wrong binary code springs the trap.

## Checked against the game

This guide was replayed against the integrated game (`escape.exe` built from `main`), and every claim above holds:

- `1 2 3 4 5 6 7 0110 8` reaches the victory screen with `[WIN] deaths=0`.
- `1 3 2 4 6 5 7 0110 8` (steps 2/3 and 5/6 swapped) also wins, and so does trying the bed and the door again (they only print a remark).
- Each of the three deaths prints `[DEAD]`, then `[RESTART]`, and puts you back in the cellar with the death count raised by one.
- Dying once and then playing the winning order ends with `[WIN] deaths=1`.

The menu lists 8 objects, and the winning order uses all 8 of them once, plus the code.
