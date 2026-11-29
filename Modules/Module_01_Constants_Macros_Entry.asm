; Module 1: Constants, Macros, and Program Start

        cpu     186                       ; 16-bit 80186 mode (enables PUSHA/POPA)
        bits    16
        org     100h                      ; DOS .COM files start at offset 100h
SCREEN_W        equ     320
SCREEN_H        equ     200
VGA_SEG         equ     0A000h
TILE_SIZE       equ     16
MAP_W           equ     60
MAP_H           equ     12
VIS_COLS        equ     20
WORLD_W         equ     MAP_W*TILE_SIZE
MAX_CAMERA      equ     WORLD_W-SCREEN_W
GROUND_Y        equ     10*TILE_SIZE
TILE_SKY        equ     0
TILE_GROUND     equ     1
TILE_BRICK      equ     2
TILE_Q_COIN     equ     3
TILE_Q_MUSH     equ     4
TILE_EMPTY      equ     5
TILE_PIPE_TL    equ     6
TILE_PIPE_TR    equ     7
TILE_PIPE_BL    equ     8
TILE_PIPE_BR    equ     9
TILE_STAIR      equ     10
TILE_COIN       equ     11
TILE_FLAG       equ     12
TILE_KINDS      equ     13
COL_BLACK       equ     0
COL_SKY         equ     9
COL_GROUND      equ     6
COL_GRASS       equ     2
COL_BRICK       equ     4
COL_MORTAR      equ     7
COL_PIPE        equ     2
COL_PIPE_HI     equ     10
COL_QBLOCK      equ     14
COL_QMARK       equ     6
COL_EMPTY       equ     8
COL_STAIR       equ     7
COL_COIN        equ     14
COL_HERO        equ     12
COL_ENEMY       equ     5
COL_HUD         equ     1
COL_TEXT        equ     15
COLOUR_COUNT    equ     16
COL_SKIN        equ     16
COL_OUTLINE     equ     17
DS_MIRROR       equ     1
DS_HALF         equ     2
DS_TALL         equ     4
PALETTE_COUNT   equ     2
SPRITE_CHARS    equ     11
SPRITE_BYTES    equ     9*256+3*512
FB_PARAS        equ     0FA0h             ; 64000 bytes / 16 = 4000 paragraphs
CAMERA_FOLLOW_X equ     160
WALK_ACCEL      equ     0080h
BRAKE_ACCEL     equ     0100h
FRICTION        equ     0040h
MAX_WALK        equ     0300h
MAX_RUN         equ     0500h
GRAVITY         equ     0100h
MAX_FALL        equ     0800h
JUMP_START      equ     0F500h
JUMP_CUT        equ     0FC00h
STOMP_BOUNCE    equ     0FA00h
STOMP_BOUNCE_HI equ     0F600h
GOOMBA_SPEED    equ     0100h
KOOPA_SPEED     equ     0180h
SHELL_SPEED     equ     0600h
MUSH_SPEED      equ     0200h
INVULN_TICKS    equ     60
FLAT_TICKS      equ     30
KICK_GRACE      equ     8
HERO_START_X    equ     32
HERO_START_Y    equ     GROUND_Y-TILE_SIZE
HERO_BOX_X      equ     2
HERO_BOX_W      equ     12
PLAY_HOLD       equ     45
E_TYPE          equ     0
E_STATE         equ     1
E_X             equ     2
E_Y             equ     6
E_VY            equ     10
E_TIMER         equ     12
E_DIR           equ     14
E_FLAGS         equ     15
E_SIZE          equ     16
ENT_MAX         equ     12
T_NONE          equ     0
T_GOOMBA        equ     1
T_KOOPA         equ     2
T_SHELL         equ     3
T_MUSH          equ     4
ST_WAIT         equ     0
ST_WALK         equ     1
ST_FLAT         equ     2
ST_STILL        equ     3
ST_SLIDE        equ     4
ENEMY_COUNT     equ     6
FONT_COUNT      equ     48
GS_TITLE        equ     0
GS_PLAYING      equ     1
GS_PAUSED       equ     2
GS_DYING        equ     3
GS_LIFELOST     equ     4
GS_WINSEQ       equ     5
GS_LEVELDONE    equ     6
GS_GAMEOVER     equ     7
GS_EXIT         equ     8
DEATH_GRAVITY   equ     0040h
DEATH_MAX_FALL  equ     0400h
MAX_CATCHUP     equ     5
GROUND_ROW      equ     10
TILE_VARIANTS   equ     14
TILE_GRASS_VARIANT equ  13
HUD_PARAS       equ     140h
DEATH_V0        equ     0FB1Ah
DYING_TICKS     equ     45
LIFELOST_TICKS  equ     60
WIN_SLIDE       equ     4
WIN_WAIT        equ     30
FLAG_BASE_Y     equ     9*TILE_SIZE
POLE_HERO_X     equ     56*TILE_SIZE
BONUS_PER_SEC   equ     50
DECO_COUNT      equ     9
PIT_DIVISOR     equ     39773             ; 1193182 Hz / 39773 = 30 Hz timer
TICKS_PER_SEC   equ     30
KEY_COUNT       equ     9
SC_ESC          equ     01h
SC_ENTER        equ     1Ch
SC_P            equ     19h
SC_M            equ     32h
SC_LSHIFT       equ     2Ah
SC_SPACE        equ     39h
SC_LEFT         equ     4Bh
SC_RIGHT        equ     4Dh
SC_UP           equ     48h
SC_DOWN         equ     50h
START_LIVES     equ     3
MAX_LIVES       equ     99
LEVEL_TIME      equ     300
MAX_SCORE       equ     999999
SND_REST        equ     1
N_G4            equ     1193182/392
N_A4            equ     1193182/440
N_B4            equ     1193182/494
N_C5            equ     1193182/523
N_E5            equ     1193182/659
N_G5            equ     1193182/784
N_B5            equ     1193182/988
N_C6            equ     1193182/1047
N_D6            equ     1193182/1175
N_E6            equ     1193182/1319
N_G6            equ     1193182/1568
SND_JUMP        equ     0
SND_COIN        equ     1
SND_STOMP       equ     2
SND_BUMP        equ     3
SND_BREAK       equ     4
SND_SPROUT      equ     5
SND_POWERUP     equ     6
SND_KICK        equ     7
SND_HURT        equ     8
SND_1UP         equ     9
SND_FLAG        equ     10
SND_FANFARE     equ     11
SND_DEATH       equ     12
SND_GAMEOVER    equ     13
SND_MENU        equ     14
SND_START       equ     15
SND_PAUSE       equ     16
CHECK_KEY       equ     5A3Ch             ; XOR key to verify HISCORE.DAT
%macro  FILL 5
        push    %1
        push    %2
        push    %3
        push    %4
        push    %5
        call    FillRect
%endmacro
%macro  TRECT 5
        mov     ax,si
        add     ax,%1
        push    ax
        mov     ax,di
        add     ax,%2
        push    ax
        push    %3
        push    %4
        push    %5
        call    FillRect
%endmacro
%macro  LJE 1
        jne      %%skip
        jmp     near %1
%%skip:
%endmacro
%macro  LJNE 1
        je      %%skip
        jmp     near %1
%%skip:
%endmacro
%macro  LJZ 1
        jnz      %%skip
        jmp     near %1
%%skip:
%endmacro
%macro  LJNZ 1
        jz      %%skip
        jmp     near %1
%%skip:
%endmacro
%macro  LJL 1
        jge      %%skip
        jmp     near %1
%%skip:
%endmacro
%macro  LJGE 1
        jl      %%skip
        jmp     near %1
%%skip:
%endmacro
%macro  LJLE 1
        jg      %%skip
        jmp     near %1
%%skip:
%endmacro
%macro  LJG 1
        jle      %%skip
        jmp     near %1
%%skip:
%endmacro
%macro  LJB 1
        jae      %%skip
        jmp     near %1
%%skip:
%endmacro
%macro  LJAE 1
        jb      %%skip
        jmp     near %1
%%skip:
%endmacro
%macro  LJBE 1
        ja      %%skip
        jmp     near %1
%%skip:
%endmacro
%macro  LJA 1
        jbe      %%skip
        jmp     near %1
%%skip:
%endmacro
%macro  LJS 1
        jns      %%skip
        jmp     near %1
%%skip:
%endmacro
%macro  LJNS 1
        js      %%skip
        jmp     near %1
%%skip:
%endmacro
%macro  LLOOP 1
        dec     cx
        jz      %%skip
        jmp     near %1
%%skip:
%endmacro

; Program entry point: jump to main
start:
        jmp     main
