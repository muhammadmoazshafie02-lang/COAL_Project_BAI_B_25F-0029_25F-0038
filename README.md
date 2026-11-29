# Super Mario Engine

**EL2003 Computer Organization and Assembly Language - Semester Project**
16-bit real-mode x86 assembly (NASM, `.COM` file), run in DOSBox.

---

## 1. Team

| | Name | Roll number | Modules built |
|---|---|---|---|
| Member 1 | Muhammad Moaz Shafie | 25F-0029 | Modules 8, 10 - 16, 18 |
| Member 2 | Sahrish Batool | 25F-0038 | Modules 1 - 7, 9, 17 |

**Lab instructor:** Muhammad Hassan Sami

Group: `02` (section `AI_3B`)

### Module ownership

| No. | Module | File | Built by |
|---|---|---|---|
| 1 | Constants, macros and program entry | `Modules/Module_01_Constants_Macros_Entry.asm` | Sahrish Batool |
| 2 | Video mode 13h, pixels and rectangles | `Modules/Module_02_Video_Pixels_Rectangles.asm` | Sahrish Batool |
| 3 | Level map, tile drawing, tile cache, scrolling map | `Modules/Module_03_Level_Map_Tiles.asm` | Sahrish Batool |
| 4 | Sprites | `Modules/Module_04_Sprites.asm` | Sahrish Batool |
| 5 | Frame buffer and camera | `Modules/Module_05_Frame_Buffer_Camera.asm` | Sahrish Batool |
| 6 | Keyboard and timer interrupts, game clock | `Modules/Module_06_Keyboard_Timer_Interrupts.asm` | Sahrish Batool |
| 7 | Fixed-point and collision helpers | `Modules/Module_07_Fixedpoint_Collision_Helpers.asm` | Sahrish Batool |
| 8 | Score, coins and lives | `Modules/Module_08_Score_Coins_Lives.asm` | Muhammad Moaz Shafie |
| 9 | Player physics and collision | `Modules/Module_09_Player_Physics_Collision.asm` | Sahrish Batool |
| 10 | Blocks, coins and power-ups | `Modules/Module_10_Blocks_Coins_Powerups.asm` | Muhammad Moaz Shafie |
| 11 | Enemies and shells | `Modules/Module_11_Enemies_Shells.asm` | Muhammad Moaz Shafie |
| 12 | Level reset and game rules | `Modules/Module_12_Level_Reset_Game_Rules.asm` | Muhammad Moaz Shafie |
| 13 | HUD, text and drawing | `Modules/Module_13_Hud_Text_Drawing.asm` | Muhammad Moaz Shafie |
| 14 | Game states, screens and menus | `Modules/Module_14_Game_States_Screens.asm` | Muhammad Moaz Shafie |
| 15 | Sound (bonus) | `Modules/Module_15_Sound.asm` | Muhammad Moaz Shafie |
| 16 | High score (bonus) | `Modules/Module_16_High_Score.asm` | Muhammad Moaz Shafie |
| 17 | Main program and data | `Modules/Module_17_Main_Program_Data.asm` | Sahrish Batool |
| 18 | Intro / welcome screen (bonus) | `Modules/Module_18_Intro_Screen.asm` | Muhammad Moaz Shafie |

`Mario.asm` is the combined source file: it contains the 18 modules joined in this order: 1 to 16, then 18, then 17.
The order must not be changed: the macros and constants of Module 1 have to be defined first, and Module 17
(main loop and data) must come last. The individual module files are kept in the repository so that each
member's work can be read separately.

---

## 2. Build steps

Tools: **NASM** (assembler), **DOSBox** (runs the DOS program), **AFD** (file / hex viewer,
useful to inspect `MARIO.COM` and `HISCORE.DAT`). `nasm.exe` and `AFD.EXE` are included in the
repository, and a ready-built `MARIO.COM` and `HISCORE.DAT` are included as well.

1. Put the project folder somewhere without spaces, for example `C:\mario_project`.
2. Open a Windows command prompt in that folder and run

   ```
   nasm -f bin Mario.asm -o MARIO.COM
   ```
   (use `nasm.exe` from the project folder if NASM is not installed system-wide).
3. NASM must finish without messages. The result is `MARIO.COM` (about 15.5 KB).

Always run NASM from the folder that contains `Mario.asm`.

## 3. Run steps (DOSBox)

Start DOSBox and type:

```
mount c C:\mario_project
c:
MARIO
```

The folder must be mounted **writable** (the default) so the high score can be saved.
To leave the game, choose EXIT on the title screen or press Esc on the title screen; the
program restores the keyboard, the timer and text mode before it returns to DOS.

---

## 4. Controls (Appendix A.3)

| Key | Scan code | Action |
|---|---|---|
| Left arrow | 4Bh | Walk left |
| Right arrow | 4Dh | Walk right |
| Left Shift | 2Ah | Hold to run |
| Space | 39h | Jump (hold for a higher jump, release for a short hop; also higher stomp bounce); skips the intro screen |
| Up / Down arrow | 48h / 50h | Move the title menu highlight |
| Enter | 1Ch | Select a menu line, continue on the end screens, skip the intro screen |
| P | 19h | Pause / resume |
| Esc | 01h | Playing: back to the title. Paused: back to the title. Title: exit to DOS. Intro screen: skip |
| M | 32h | Sound on / off (bonus feature) |

The grey arrow keys send an `E0h` prefix; the keyboard handler ignores the prefix and also
drops the "fake shift" codes that a PC sends with them while Num Lock is on.

---

## 5. Memory choices

* **Program segment.** The game is a single-segment `.COM` program (`org 100h`). Code and
  initialised data are in the file. The map copies, the sprite bitmaps and the tile pictures
  (`level_orig`, `level_work`, `sprite_bmp`, `tile_bmp`) are *uninitialised areas*: they are
  absolute addresses placed after the program image with `equ $`, so they take no space in
  `MARIO.COM`. The stack is the DOS default at the top of the same segment.
* **Frame buffer.** The off-screen picture (64000 bytes = `0FA0h` paragraphs) lives in the
  64 KB segment directly above the program segment: `fb_seg = CS + 1000h`. Behind it is a
  second small area, `hud_seg = fb_seg + 0FA0h`, that holds the 320 x 16 status-bar picture
  (`140h` paragraphs).
* **How it is reserved.** No DOS memory call is used. A `.COM` program owns all free
  conventional memory up to the top-of-memory segment stored at `PSP:0002`. `AllocFrameBuffer`
  computes the two segments and checks that the end of the HUD area is not above that value.
  If it is, the program prints "Not enough memory for the frame buffer." and ends with
  return code 1.
* **Drawing target.** One variable, `draw_seg`, tells every drawing routine where to write.
  It points to the frame buffer during the game. The HUD bar is drawn into `hud_seg` only
  when a number changes, then copied. At the end of every frame `CopyFrame` moves the whole
  buffer to video memory (`A000h`) with one `REP MOVSW` of 32000 words.
* **Interrupt vectors.** INT 09h (keyboard) and INT 08h (timer) are saved with INT 21h
  AH=35h, replaced with our handlers (AH=25h) and always restored in `RestoreHandlers`.

---

## 6. Game states and debug keys

The game is a state machine. The variable `state` selects a procedure in a jump table
(`state_table`); a second table (`enter_table`) holds the one-time action that runs when a
state is entered.

| State | What happens | Leaves to |
|---|---|---|
| INTRO | 15-second typewriter welcome screen with the team members and the lab instructor; runs once at start-up, before the title screen | TITLE (after 15 s, or Enter / Space / Esc) |
| TITLE | Scenery, title panel, START / EXIT menu, high score, sound indicator, credits plaque (names, roll numbers, lab instructor) | PLAYING (Enter on START), EXIT |
| PLAYING | One game step per timer tick: Mario, enemies, interactions, clock, coins, flag, death tests, camera; then one drawn frame | PAUSED (P), TITLE (Esc), DYING, WIN SEQUENCE |
| PAUSED | Frozen picture with the PAUSED panel, level clock stopped | PLAYING (P), TITLE (Esc) |
| DYING | Mario hops about 48 pixels and falls through the floor (about 1.5 s) | LIFE LOST, or GAME OVER when no life is left |
| LIFE LOST | "WORLD 1-1 / x lives / GET READY" screen for 2 s; level is reset, score and coins are kept | PLAYING |
| WIN SEQUENCE | Mario snaps to the flag pole, slides down, disappears for 1 s | LEVEL COMPLETE |
| LEVEL COMPLETE | Score with time bonus (seconds left x 50), coins, time left, high score | TITLE (Enter) |
| GAME OVER | Final score and high score | TITLE (Enter) |
| EXIT | Falls into `quit`: sound off, vectors and timer rate restored, text mode, DOS | - |

**Debug keys:** there are none. The program contains no hidden or debug keys.

---

## 7. Deviations from the manual, bonus features and known limitations

### Deviations
* **Game time scale x2.** The manual's physics table gives speeds for about 30 frames per
  second, which felt slow. Every speed is doubled and every acceleration (gravity, friction,
  braking) is multiplied by 4. The jump height (60.5 px = 3.8 tiles) and all distances (pit
  crossing, pipe clearing) are unchanged; things only happen twice as fast.
* **Tick-based steps.** The game runs one step per elapsed timer tick (`GetTicks`, at most 5
  per drawn frame), so the speed does not depend on how fast the PC draws.
* **Timer at 30 Hz.** The PIT is reprogrammed to 30 ticks per second; the BIOS handler is still
  chained at 18.2 Hz so the DOS clock keeps correct time.
* **Cached graphics.** Tile pictures are drawn once (`BuildTileCache`) and blitted; the HUD bar is
  redrawn only when a value changes.

### Bonus features
1. **Sound (Module 15).** PC-speaker sound effects for jump, coin, stomp, bump, brick break,
   mushroom, power-up, shell kick, hurt, 1-UP, flag, level clear, death, game over, menu and
   pause. A sequencer advances one step per frame; a stronger sound is not interrupted by a
   weaker one. **M** switches sound on and off.
2. **High score (Module 16).** The record is stored in `HISCORE.DAT` (6 bytes: 32-bit score and a
   checksum word), loaded at start-up, saved when beaten and shown on the title,
   level-complete and game-over screens with a "NEW HIGH SCORE!" message.
3. **Intro screen (Module 18).** A 15-second typewriter welcome screen with the team members and
   the lab instructor appears before the title screen; Enter, Space or Esc skips it.

### Known limitations
* One level (World 1-1) with a fixed enemy layout of 4 Goombas and 2 Koopas (`enemy_init`).
* Sound is a single square-wave voice on the PC speaker; there is no volume control and no
  Sound Blaster / AdLib output.
* The high score file is written in the current DOS directory. If the folder is mounted
  read-only the save is skipped without a message. The checksum only detects accidental damage.
* The entity table holds 12 records; if it is full, a block cannot spawn a mushroom.
* On a very slow machine at most 5 game steps are caught up per frame, so the game then runs
  slower than real time.
* Colours come from the default VGA palette plus two custom entries (skin and outline).

---

## 8. Repository layout

```
COAL_Project_BAI_B_25F-0029_25F-0038/
├── Modules/                      the 18 module files, one per module (see section 1)
├── .gitignore
├── AFD.EXE                       file / hex viewer
├── COAL_Project_Report_BAI_B_25F-0029_25F-0038   project report
├── HISCORE.DAT                   saved high score (6 bytes)
├── MARIO.COM                     the built game (run in DOSBox)
├── Mario.asm                     combined source, all 18 modules in one file
├── Module_01_Constants_Macros_Entry.asm  ...  Module_18_Intro_Screen.asm
│                                 the 18 module files, also kept in the repository root
├── nasm.exe                      assembler
└── README.md
```
