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
| 7 | `7`, then `23` | Vault panel | open grate, clue A, clue B | the exit token |
| 8 | `8` | Exit gate | token | you escape |

The full input is:

```
1 2 3 4 5 6 7 23 8
```

Each object checks what you already have, not what you did last, so some steps can swap:

- Steps 2 and 3 can go in either order, because the markings and the stone both need only the lamp.
- Steps 5 and 6 can also go in either order, because the plaque and the lever both need only the open door.

Using an object again after it has worked is harmless. It shows its success text again.

## The three deaths

Most mistakes only print a hint. These three kill you:

1. **Loose stone before the lamp.** You reach into the dark and a trap snaps shut. Use the bed first.
2. **Exit gate before the token.** The alarm sounds and the guards arrive. Open the vault first.
3. **Wrong vault code.** The trap inside the vault is released. Work out the code below before you type it.

Every death shows a death screen and then restarts the game at the first menu. You lose every item and every solved step, so you start again from step 1. The program does not close, and the death counter keeps counting. The victory screen shows how many deaths it took you to escape.

## The combination lock

The wall markings give **A = 5**. The plaque gives **B = 3** and the rule: shift the first number left by two, then XOR it with the second.

1. **Shift left by two (`shl`).** Shifting left moves every bit two places to the left and fills the right with zeros, which multiplies the number by 4.

   ```
   A         =  5  =  00101
   A shl 2   = 20  =  10100
   ```

2. **XOR with B (`xor`).** XOR compares the two numbers bit by bit. A result bit is 1 when the two bits differ and 0 when they match.

   ```
         10100   (20)
     xor 00011   ( 3)
         -----
         10111   (23)
   ```

The code is **23**. At the vault panel, choose `7`, then type `23` at the code prompt.

## Checked against the game

This guide was replayed against the integrated game (`escape.exe` built from `main`), and every claim above holds:

- `1 2 3 4 5 6 7 23 8` reaches the victory screen with `[WIN] deaths=0`.
- `1 3 2 4 6 5 7 23 8` (steps 2/3 and 5/6 swapped) also wins, and so does repeating the bed and the door.
- Each of the three deaths prints `[DEAD]`, then `[RESTART]`, and puts you back in the cellar with the death count raised by one.
- Dying once and then playing the winning order ends with `[WIN] deaths=1`.

The menu lists 8 objects, and the winning order uses all 8 of them once, plus the code.
