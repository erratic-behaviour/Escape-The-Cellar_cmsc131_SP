# Escape the Cellar: walkthrough

This guide gives the winning order, the four ways to die, and how to work out the vault code. Menu numbers and clue values come from CONTRACT A.

## Winning order

Type each number at the `>` prompt.

| Step | Menu | Object | Needs | What you get |
| ---: | ---: | --- | --- | --- |
| 1 | `1` | Bed | nothing | the lamp (the cellar is lit) |
| 2 | `2` | Wall markings | lamp | clue A = 5, and the shift (2 arrows) |
| 3 | `3` | Loose stone | lamp | the rusty key |
| 4 | `4`, then `1` | Cell door | key | the door opens onto a dark corridor; `1` lights it with the lamp |
| 5 | `5` | Wall plaque | open door | clue B = 3 and the rule |
| 6 | `6` | Lever | open door | the vault grate rises |
| 7 | `7`, then `10111` | Vault panel | open grate, clue A, clue B | the exit token |
| 8 | `8` | Exit gate | token | you escape |

The full input is:

```
1 2 3 4 1 5 6 7 10111 8
```

Each object checks what you already have, not what you did last, so some steps can swap:

- Steps 2 and 3 can go in either order, because the markings and the stone both need only the lamp.
- Steps 5 and 6 can also go in either order, because the plaque and the lever both need only the open door.

Opening the cell door shows a second menu, because the corridor is dark:

```
[DARK] It's dark in here.
1. Use the oil lamp
2. Feel around the area
3. Go back to the cell
```

`1` lights the corridor and opens the way. `3` takes you back to the cell with the door shut, so you can try again. `2` is a trap (see below).

Using an object again after it has worked does nothing. The game prints a short `[HINT]` remark instead, such as "You've already searched the straw bed. Are you okay?"

## The four deaths

Most mistakes only print a hint. These four kill you. Before the first two, your character has doubts and asks:

```
[HINT] Am I really going to put my hand inside a dark hole??!
What if there's a flesh-eating thingamajig in there??
1. Do it anyway
2. Back off
```

`2` backs off safely. `1` goes ahead.

1. **Loose stone before the lamp.** You reach into the dark and a trap snaps shut. Use the bed first.
2. **Exit gate before the token.** The alarm sounds and the guards arrive. Open the vault first.
3. **Wrong vault code.** The trap inside the vault is released. Work out the code below before you type it.
4. **Feeling around the dark corridor.** You fall into a pit. Use the lamp instead.

Every death shows a death screen and then restarts the game at the first menu. You lose every item and every solved step, so you start again from step 1. The program does not close, and the death counter keeps counting. The victory screen shows how many deaths it took you to escape.

## The combination lock

The wall markings give **A = 5**, with 2 arrows above it pointing left, each half as long as the 5: move it 2 places to the left. The plaque gives **B = 3** and the rule: XOR it with the first number, once it has moved.

1. **Shift left by two (`shl`).** Every bit moves two places to the left, and zeros fill in on the right. That multiplies the number by 4.

   ```
   A         =  5  =  00101
   A shl 2   = 20  =  10100
   ```

2. **XOR with B (`xor`).** A result bit is 1 when the two bits differ and 0 when they match.

   ```
         10100   (20)
     xor 00011   ( 3)
         -----
         10111   (23)
   ```

The panel has only two buttons, 1 and 0, and 5 slots, so you key the result in binary. At the vault panel, choose `7`, then type `10111`. Anything other than 1s and 0s, or more than 5 digits, gets a hint and another try. Leading zeros are ignored, so `010111` also works. A wrong binary code springs the trap. To leave the panel without entering a code, type `B`.

## Checked against the game

This guide was replayed against the integrated game (`escape.exe` built from `main`), and every claim above holds:

- `1 2 3 4 1 5 6 7 10111 8` reaches the victory screen with `[WIN] deaths=0`.
- `1 3 2 4 1 6 5 7 10111 8` (steps 2/3 and 5/6 swapped) also wins, and so does trying the bed again (it only prints a remark).
- Each of the four deaths prints `[DEAD]`, then `[RESTART]`, and puts you back in the cellar with the death count raised by one.
- Dying once and then playing the winning order ends with `[WIN] deaths=1`.

The menu lists 8 objects, and the winning order uses all 8 of them once, plus the code.
