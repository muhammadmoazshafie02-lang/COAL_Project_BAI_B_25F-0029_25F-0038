; Super Mario Engine - 16-bit x86 Assembly (NASM + DOSBox)
; Build: nasm -f bin Mario_Updated_v3.asm -o MARIO.COM
; Run  : DOSBox -> MARIO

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
SC_T            equ     14h               ; T key: toggle Day/Night theme
THEME_PAL_COUNT equ     5
STAR_COUNT      equ     16
CLOUD_COUNT     equ     4
CASTLE_X        equ     914               ; End-of-level castle world X
CASTLE_DOOR_X   equ     928               ; X where Mario enters castle door
WIN_WALK_SPD    equ     0100h             ; 1.0 px/tick walk into castle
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

; =====================================================================
; SECTION: VGA Video Mode, Pixels, and Rectangles
; =====================================================================
; Switch to VGA 320x200 256-color mode
SetVideoMode13:
        push    ax
        mov     ax,0013h                  ; INT 10h AH=00h: VGA 320x200 256-color
        int     10h
        pop     ax
        ret

; Return to normal DOS 80x25 text mode
SetTextMode:
        push    ax
        mov     ax,0003h                  ; INT 10h AH=00h: 80x25 text mode
        int     10h
        pop     ax
        ret

; Draw one pixel at (x, y) if inside screen
PutPixel:
        push    bp
        mov     bp,sp
        push    ax
        push    bx
        push    di
        push    es
        mov     ax,[bp+8]
        mov     bx,[bp+6]
        cmp     ax,SCREEN_W
        jae     .skip
        cmp     bx,SCREEN_H
        jae     .skip
        mov     di,bx
        shl     di,8
        shl     bx,6
        add     di,bx                     ; y*256 + y*64 = y*320 (faster than MUL)
        add     di,ax
        mov     es,[draw_seg]
        mov     al,[bp+4]
        mov     [es:di],al
.skip:  pop     es
        pop     di
        pop     bx
        pop     ax
        pop     bp
        ret     6

; Draw filled rectangle with screen edge clipping
FillRect:
        push    bp
        mov     bp,sp
        pusha
        push    es
        mov     es,[draw_seg]
        mov     ax,[bp+12]
        mov     bx,[bp+10]
        mov     cx,[bp+8]
        mov     dx,[bp+6]
        cmp     ax,0
        jge     .left_ok
        add     cx,ax
        xor     ax,ax
.left_ok:
        cmp     bx,0
        jge     .top_ok
        add     dx,bx
        xor     bx,bx
.top_ok:
        mov     si,SCREEN_W
        sub     si,ax
        cmp     cx,si
        jle     .right_ok
        mov     cx,si
.right_ok:
        mov     si,SCREEN_H
        sub     si,bx
        cmp     dx,si
        jle     .bottom_ok
        mov     dx,si
.bottom_ok:
        cmp     cx,0
        jle     .done
        cmp     dx,0
        jle     .done
        mov     di,bx
        shl     di,8
        shl     bx,6
        add     di,bx
        add     di,ax
        mov     al,[bp+4]
        mov     bx,dx
        cld
.row:   push    di
        push    cx
        rep     stosb                     ; Fast row fill using string instruction
        pop     cx
        pop     di
        add     di,SCREEN_W
        dec     bx
        jnz     .row
.done:  pop     es
        popa
        pop     bp
        ret     10

; =====================================================================
; SECTION: Level Map and Tile Drawing
; =====================================================================
; Convert text map into numeric tile codes
BuildLevel:
        pusha
        mov     si,level_text
        mov     di,level_orig
        mov     cx,MAP_W*MAP_H
.next:  mov     al,[si]
        inc     si
        xor     bx,bx
.find:  cmp     al,[tile_chars+bx]
        je      .found
        inc     bx
        cmp     bx,TILE_KINDS
        jb      .find
        xor     bx,bx
.found: mov     [di],bl
        inc     di
        loop    .next
        popa
        ret

; Restore working map from original map
ResetMap:
        push    cx
        push    si
        push    di
        push    es
        push    ds
        pop     es
        mov     si,level_orig
        mov     di,level_work
        mov     cx,(MAP_W*MAP_H)/2
        cld
        rep     movsw                     ; Fast 16-bit copy: restore working map
        pop     es
        pop     di
        pop     si
        pop     cx
        ret

; Get tile code at world pixel (px, py)
GetTile:
        push    bp
        mov     bp,sp
        push    bx
        push    dx
        mov     bx,[bp+6]
        mov     ax,[bp+4]
        cmp     bx,0
        jl      .solid
        cmp     bx,WORLD_W
        jge     .solid
        cmp     ax,0
        jl      .sky
        cmp     ax,MAP_H*TILE_SIZE
        jge     .sky
        shr     ax,4
        mov     dx,ax
        shl     ax,6
        shl     dx,2
        sub     ax,dx                     ; row*64 - row*4 = row*60 (map width=60)
        shr     bx,4
        add     bx,ax
        mov     al,[level_work+bx]
        xor     ah,ah
        jmp     .out
.solid: mov     ax,TILE_GROUND
        jmp     .out
.sky:   xor     ax,ax
.out:   pop     dx
        pop     bx
        pop     bp
        ret     4

; Draw one 16x16 tile using jump table
DrawTile:
        push    bp
        mov     bp,sp
        pusha
        mov     si,[bp+8]
        mov     di,[bp+6]
        mov     bx,[bp+4]
        cmp     bx,TILE_KINDS
        jb      .known
        xor     bx,bx
.known: shl     bx,1
        jmp     word [draw_table+bx]      ; Jump table indexed by tile code

DT_sky:
        TRECT   0,0,16,16,COL_SKY
        jmp     DT_done

DT_ground:
        TRECT   0,0,16,16,COL_GROUND
        TRECT   0,15,16,1,COL_BLACK
        TRECT   15,0,1,16,COL_BLACK
        cmp     di,GROUND_Y
        LJNE     DT_done
        TRECT   0,0,16,3,COL_GRASS
        jmp     DT_done

DT_brick:
        TRECT   0,0,16,16,COL_BRICK
        TRECT   0,5,16,1,COL_MORTAR
        TRECT   0,10,16,1,COL_MORTAR
        TRECT   0,15,16,1,COL_MORTAR
        TRECT   7,0,1,5,COL_MORTAR
        TRECT   3,6,1,4,COL_MORTAR
        TRECT   11,6,1,4,COL_MORTAR
        TRECT   7,11,1,4,COL_MORTAR
        jmp     DT_done

DT_question:
        TRECT   0,0,16,16,COL_QBLOCK
        TRECT   0,0,16,1,COL_QMARK
        TRECT   0,15,16,1,COL_QMARK
        TRECT   0,0,1,16,COL_QMARK
        TRECT   15,0,1,16,COL_QMARK
        TRECT   5,3,6,2,COL_QMARK
        TRECT   9,5,2,3,COL_QMARK
        TRECT   6,7,4,2,COL_QMARK
        TRECT   6,9,2,2,COL_QMARK
        TRECT   6,12,2,2,COL_QMARK
        jmp     DT_done

DT_empty:
        TRECT   0,0,16,16,COL_EMPTY
        TRECT   0,0,16,1,COL_BLACK
        TRECT   0,15,16,1,COL_BLACK
        TRECT   0,0,1,16,COL_BLACK
        TRECT   15,0,1,16,COL_BLACK
        jmp     DT_done

DT_pipe_tl:
        TRECT   0,0,16,16,COL_PIPE
        TRECT   3,1,3,14,COL_PIPE_HI
        TRECT   0,0,16,1,COL_BLACK
        TRECT   0,15,16,1,COL_BLACK
        TRECT   0,0,1,16,COL_BLACK
        jmp     DT_done

DT_pipe_tr:
        TRECT   0,0,16,16,COL_PIPE
        TRECT   0,0,16,1,COL_BLACK
        TRECT   0,15,16,1,COL_BLACK
        TRECT   15,0,1,16,COL_BLACK
        jmp     DT_done

DT_pipe_bl:
        TRECT   0,0,16,16,COL_SKY
        TRECT   2,0,14,16,COL_PIPE
        TRECT   5,0,3,16,COL_PIPE_HI
        TRECT   2,0,1,16,COL_BLACK
        jmp     DT_done

DT_pipe_br:
        TRECT   0,0,16,16,COL_SKY
        TRECT   0,0,14,16,COL_PIPE
        TRECT   13,0,1,16,COL_BLACK
        jmp     DT_done

DT_stair:
        TRECT   0,0,16,16,COL_STAIR
        TRECT   0,0,16,1,COL_TEXT
        TRECT   0,0,1,16,COL_TEXT
        TRECT   0,15,16,1,COL_EMPTY
        TRECT   15,0,1,16,COL_EMPTY
        jmp     DT_done

DT_coin:
        TRECT   0,0,16,16,COL_SKY
        TRECT   5,2,6,12,COL_COIN
        TRECT   4,4,8,8,COL_COIN
        TRECT   7,4,2,8,COL_QMARK
        jmp     DT_done

DT_flag:
        TRECT   0,0,16,16,COL_SKY
        TRECT   7,0,2,16,COL_TEXT

DT_done:
        popa
        pop     bp
        ret     6

; Draw visible map columns using camera_x
DrawMap:
        push    bp
        mov     bp,sp
        pusha
        mov     ax,[bp+4]
        mov     bx,ax
        shr     bx,4
        and     ax,15                     ; camera_x mod 16 for 1-pixel scrolling
        neg     ax
        push    ax
        xor     si,si
.column:mov     ax,bx
        add     ax,si
        cmp     ax,MAP_W
        LJAE     .done
        mov     di,ax
        mov     ax,si
        shl     ax,4
        add     ax,[bp-18]
        mov     dx,ax
        xor     cx,cx
.row:   cmp     byte [level_work+di],TILE_SKY
        je      .next
        push    dx
        mov     ax,cx
        shl     ax,4
        push    ax
        mov     al,[level_work+di]
        xor     ah,ah
        cmp     al,TILE_GROUND
        jne     .picture
        cmp     cx,GROUND_ROW
        jne     .picture
        mov     al,TILE_GRASS_VARIANT
.picture:
        shl     ax,8
        add     ax,tile_bmp
        push    ax
        call    BlitTile
.next:  add     di,MAP_W
        inc     cx
        cmp     cx,MAP_H
        jb      .row
        inc     si
        cmp     si,VIS_COLS+1
        LJB      .column
.done:  pop     ax
        popa
        pop     bp
        ret     2

GrabTile:
        push    bp
        mov     bp,sp
        pusha
        push    ds
        push    es
        mov     si,[bp+6]
        mov     di,[bp+4]
        push    cs
        pop     es
        mov     ax,[draw_seg]
        mov     ds,ax
        mov     cx,TILE_SIZE
        cld
.row:   push    cx
        mov     cx,TILE_SIZE/2
        rep     movsw
        pop     cx
        add     si,SCREEN_W-TILE_SIZE
        loop    .row
        pop     es
        pop     ds
        popa
        pop     bp
        ret     4

; Pre-draw all tiles once into cache for speed
BuildTileCache:
        pusha
        xor     si,si
.tile:  push    0
        push    0
        push    si
        call    DrawTile
        mov     ax,si
        shl     ax,8
        add     ax,tile_bmp
        push    0
        push    ax
        call    GrabTile
        inc     si
        cmp     si,TILE_KINDS
        jb      .tile
        push    0
        push    GROUND_Y
        push    TILE_GROUND
        call    DrawTile
        push    GROUND_Y*SCREEN_W
        push    tile_bmp+TILE_GRASS_VARIANT*256
        call    GrabTile
        popa
        ret

; Copy one cached 16x16 tile to frame buffer
BlitTile:
        push    bp
        mov     bp,sp
        pusha
        push    es
        mov     es,[draw_seg]
        mov     ax,[bp+8]
        mov     si,[bp+4]
        mov     cx,TILE_SIZE
        cmp     ax,0
        jge     .left_ok
        add     cx,ax
        sub     si,ax
        xor     ax,ax
.left_ok:
        mov     dx,SCREEN_W
        sub     dx,ax
        cmp     cx,dx
        jle     .right_ok
        mov     cx,dx
.right_ok:
        cmp     cx,0
        jle     .done
        mov     di,[bp+6]
        mov     bx,di
        shl     di,8
        shl     bx,6
        add     di,bx
        add     di,ax
        cld
        mov     dx,TILE_SIZE
        cmp     cx,TILE_SIZE
        jne     .clipped
.fast:  movsw
        movsw
        movsw
        movsw
        movsw
        movsw
        movsw
        movsw
        add     di,SCREEN_W-TILE_SIZE
        dec     dx
        jnz     .fast
        jmp     .done
.clipped:
        mov     bx,TILE_SIZE
        sub     bx,cx
.slow:  push    cx
        rep     movsb
        pop     cx
        add     si,bx
        add     di,SCREEN_W
        sub     di,cx
        dec     dx
        jnz     .slow
.done:  pop     es
        popa
        pop     bp
        ret     6

; =====================================================================
; SECTION: Custom Palette and Sprites
; =====================================================================
; Set custom skin and outline colors in VGA
SetPalette:
        pusha
        mov     si,palette_tab
        mov     di,PALETTE_COUNT
.entry: mov     bl,[si]
        xor     bh,bh
        mov     dh,[si+1]
        mov     ch,[si+2]
        mov     cl,[si+3]
        mov     ax,1010h                  ; INT 10h AX=1010h: set VGA palette RGB
        int     10h
        add     si,4
        dec     di
        jnz     .entry
        popa
        ret

; Apply Day or Night VGA color palette based on night_mode
ApplyThemePalette:
        pusha
        mov     si,theme_day_tab
        cmp     byte [night_mode],0
        je      .go
        mov     si,theme_night_tab
.go:    mov     di,THEME_PAL_COUNT
.entry: mov     bl,[si]
        xor     bh,bh
        mov     dh,[si+1]
        mov     ch,[si+2]
        mov     cl,[si+3]
        mov     ax,1010h                  ; INT 10h AX=1010h: update VGA DAC color
        int     10h
        add     si,4
        dec     di
        jnz     .entry
        popa
        ret

; Draw bright sun and parallax clouds when day mode is active
DrawDaySky:
        pusha
        ; Bright golden sun in upper-right sky (below 16px HUD)
        FILL    270,26,12,18,COL_COIN
        FILL    266,30,20,10,COL_COIN
        FILL    268,28,16,14,COL_COIN
        FILL    271,29,4,4,COL_TEXT       ; Sun highlight
        ; Classic pixel sun rays
        FILL    275,21,2,4,COL_COIN
        FILL    275,45,2,4,COL_COIN
        FILL    261,34,4,2,COL_COIN
        FILL    287,34,4,2,COL_COIN
        FILL    264,24,2,2,COL_COIN
        FILL    286,24,2,2,COL_COIN
        FILL    264,44,2,2,COL_COIN
        FILL    286,44,2,2,COL_COIN
        ; Fluffy white clouds with gentle parallax scrolling
        mov     bx,cloud_tab
        mov     cx,CLOUD_COUNT
.cloud: mov     ax,[bx]
        mov     dx,[camera_x]
        shr     dx,2                      ; Parallax scroll (1/4 camera speed)
        sub     ax,dx
.cwrap: cmp     ax,-36
        jge     .cx_ok
        add     ax,360
        jmp     .cwrap
.cx_ok: mov     si,ax
        mov     di,[bx+2]
        TRECT   10,0,14,4,COL_TEXT        ; Top cloud puff
        TRECT   4,4,26,6,COL_TEXT         ; Middle cloud puff
        TRECT   0,6,34,6,COL_TEXT         ; Main cloud body
        TRECT   2,11,30,3,COL_MORTAR      ; Soft bottom shading
        add     bx,4
        LLOOP   .cloud
        popa
        ret

; Draw sky scenery: Sun+Clouds in Day Mode, Moon+Stars in Night Mode
DrawNightSky:
        cmp     byte [night_mode],0
        LJNE    .night
        call    DrawDaySky
        ret
.night: pusha
        ; Crescent moon in upper-right sky (below 16px HUD)
        FILL    270,26,10,18,COL_COIN
        FILL    266,30,18,10,COL_COIN
        FILL    268,28,14,14,COL_COIN
        FILL    274,27,10,12,COL_SKY      ; Crescent cutout
        FILL    276,29,8,8,COL_SKY
        ; Twinkling stars with gentle parallax scrolling
        mov     si,star_tab
        mov     cx,STAR_COUNT
        xor     di,di
.star:  mov     ax,[si]
        mov     bx,[camera_x]
        shr     bx,2                      ; Parallax scroll (1/4 camera speed)
        sub     ax,bx
.wrap:  cmp     ax,0
        jge     .x_ok
        add     ax,SCREEN_W
        jmp     .wrap
.x_ok:  mov     dx,[si+2]
        mov     bx,[tick_count]
        shr     bx,3
        add     bx,di
        push    ax
        push    dx
        test    bx,3
        jz      .dim
        push    COL_TEXT                  ; Bright white star
        jmp     .plot
.dim:   push    COL_MORTAR                ; Soft silver twinkle
.plot:  call    PutPixel
        add     si,4
        inc     di
        LLOOP   .star
        popa
.done:  ret

; Draw classic end-of-level castle to the right of the flag pole
DrawCastle:
        pusha
        mov     si,CASTLE_X
        sub     si,[camera_x]
        cmp     si,SCREEN_W
        LJGE    .done
        cmp     si,-48
        LJLE    .done
        mov     di,GROUND_Y-52            ; Top of castle upper battlements (y=108)
        ; Upper tower battlements (3 merlons)
        TRECT   8,0,6,4,COL_BRICK
        TRECT   19,0,6,4,COL_BRICK
        TRECT   30,0,6,4,COL_BRICK
        ; Upper tower body
        TRECT   8,4,28,12,COL_BRICK
        TRECT   8,4,28,1,COL_MORTAR
        TRECT   8,10,28,1,COL_MORTAR
        ; Upper tower windows (glow gold in Night Mode, black in Day Mode)
        mov     ax,COL_BLACK
        cmp     byte [night_mode],0
        je      .win_col
        mov     ax,COL_COIN
.win_col:
        mov     bx,si
        add     bx,13
        push    bx
        mov     bx,di
        add     bx,6
        push    bx
        push    5
        push    7
        push    ax
        call    FillRect
        mov     bx,si
        add     bx,26
        push    bx
        mov     bx,di
        add     bx,6
        push    bx
        push    5
        push    7
        push    ax
        call    FillRect
        ; Lower wall battlements (left & right corners)
        TRECT   0,12,6,4,COL_BRICK
        TRECT   38,12,6,4,COL_BRICK
        ; Lower castle main body (y=124..159)
        TRECT   0,16,44,36,COL_BRICK
        TRECT   0,16,44,1,COL_MORTAR
        TRECT   0,22,44,1,COL_MORTAR
        TRECT   0,28,44,1,COL_MORTAR
        TRECT   0,34,44,1,COL_MORTAR
        TRECT   0,40,44,1,COL_MORTAR
        TRECT   0,46,44,1,COL_MORTAR
        ; Arched dark doorway (x+16..x+27, y+28..y+51)
        TRECT   18,26,8,2,COL_BLACK
        TRECT   16,28,12,24,COL_BLACK
.done:  popa
        ret

; Convert text sprite art into color bytes
BuildSprites:
        pusha
        mov     si,sprite_text
        mov     di,sprite_bmp
        mov     cx,SPRITE_BYTES
.next:  mov     al,[si]
        inc     si
        xor     bx,bx
.find:  cmp     al,[sprite_chars+bx]
        je      .found
        inc     bx
        cmp     bx,SPRITE_CHARS
        jb      .find
        xor     bx,bx
.found: mov     al,[sprite_cols+bx]
        mov     [di],al
        inc     di
        loop    .next
        popa
        ret

; Draw 16x16 or 16x32 sprite with mirror/clipping
DrawSprite:
        push    bp
        mov     bp,sp
        pusha
        push    es
        sub     sp,4
        mov     es,[draw_seg]
        mov     si,[bp+6]
        mov     ax,[bp+8]
        mov     [bp-22],ax
        mov     dx,TILE_SIZE
        test    word [bp+4],DS_TALL
        jz      .row
        mov     dx,2*TILE_SIZE
.row:   mov     ax,[bp-22]
        cmp     ax,SCREEN_H
        LJAE     .next_row
        mov     bx,ax
        shl     ax,8
        shl     bx,6
        add     ax,bx
        mov     [bp-20],ax
        xor     cx,cx
.px:    mov     di,[bp+10]
        add     di,cx
        cmp     di,SCREEN_W
        jae     .next_px
        mov     bx,cx
        test    word [bp+4],DS_MIRROR
        jz      .src_ok
        mov     bx,TILE_SIZE-1
        sub     bx,cx                     ; Mirror sprite horizontally (15 - col)
.src_ok:mov     al,[si+bx]
        or      al,al
        jz      .next_px                  ; Color 0 is transparent, skip pixel
        test    word [bp+4],DS_HALF
        jz      .put
        mov     bx,cx
        add     bx,dx
        test    bl,1
        jz      .next_px
.put:   add     di,[bp-20]
        mov     [es:di],al
.next_px:
        inc     cx
        cmp     cx,TILE_SIZE
        jb      .px
.next_row:
        add     si,TILE_SIZE
        inc     word [bp-22]
        dec     dx
        LJNZ     .row
        add     sp,4
        pop     es
        popa
        pop     bp
        ret     8

; Draw sprite in world coordinates if on screen
DrawWorldSprite:
        push    bp
        mov     bp,sp
        push    ax
        mov     ax,[bp+10]
        sub     ax,[camera_x]
        cmp     ax,-TILE_SIZE
        jle     .off
        cmp     ax,SCREEN_W
        jge     .off
        push    ax
        push    word [bp+8]
        push    word [bp+6]
        push    word [bp+4]
        call    DrawSprite
.off:   pop     ax
        pop     bp
        ret     8

; =====================================================================
; SECTION: Off-Screen Frame Buffer and Camera
; =====================================================================
; Reserve 64KB frame buffer and HUD buffer
AllocFrameBuffer:
        push    ax
        mov     ax,cs
        add     ax,1000h                  ; Frame buffer at CS + 1000h (next 64KB)
        mov     [fb_seg],ax
        add     ax,FB_PARAS
        mov     [hud_seg],ax
        add     ax,HUD_PARAS
        jc      .fail
        cmp     ax,[2]                    ; PSP:0002 = top of available DOS memory
        ja      .fail
        clc
        jmp     .out
.fail:  stc
.out:   pop     ax
        ret

; Fill frame buffer with sky and black bottom bar
ClearFrame:
        push    ax
        push    cx
        push    di
        push    es
        mov     es,[draw_seg]
        xor     di,di
        cld
        mov     ax,(COL_SKY<<8)|COL_SKY
        mov     cx,(MAP_H*TILE_SIZE*SCREEN_W)/2
        rep     stosw                     ; Fast 16-bit fill (2 pixels per write)
        xor     ax,ax
        mov     cx,((SCREEN_H-MAP_H*TILE_SIZE)*SCREEN_W)/2
        rep     stosw
        pop     es
        pop     di
        pop     cx
        pop     ax
        ret

; Copy entire frame buffer to VGA video memory
CopyFrame:
        push    ax
        push    cx
        push    si
        push    di
        push    ds
        push    es
        mov     ax,[fb_seg]
        mov     ds,ax
        mov     ax,VGA_SEG
        mov     es,ax
        xor     si,si
        xor     di,di
        mov     cx,(SCREEN_W*SCREEN_H)/2
        cld
        rep     movsw                     ; Copy 32000 words to VGA (no flicker)
        pop     es
        pop     ds
        pop     di
        pop     si
        pop     cx
        pop     ax
        ret

; Scroll camera right past center, block left edge
UpdateCamera:
        push    bp
        mov     bp,sp
        push    bx
        push    cx
        mov     ax,[bp+4]
        mov     bx,[camera_x]
        mov     cx,ax
        sub     cx,bx
        cmp     cx,CAMERA_FOLLOW_X        ; Scroll only after Mario passes x=160
        jle     .keep
        mov     cx,ax
        sub     cx,CAMERA_FOLLOW_X
        cmp     cx,MAX_CAMERA
        jle     .limited
        mov     cx,MAX_CAMERA
.limited:
        cmp     cx,bx
        jle     .keep
        mov     bx,cx
.keep:  mov     [camera_x],bx
        cmp     ax,bx
        jge     .left_ok
        mov     ax,bx
.left_ok:
        cmp     ax,WORLD_W-TILE_SIZE
        jle     .right_ok
        mov     ax,WORLD_W-TILE_SIZE
.right_ok:
        pop     cx
        pop     bx
        pop     bp
        ret     2

; =====================================================================
; SECTION: Keyboard (INT 09h) and Timer (INT 08h) Interrupts
; =====================================================================
; INT 09h ISR: update held and newly pressed keys
KeyboardHandler:
        push    ax
        push    bx
        push    ds
        push    cs
        pop     ds
        in      al,60h                    ; Read hardware scan code from port 60h
        cmp     al,0E0h                   ; E0h = extended key prefix (arrows)
        jne     .not_e0
        mov     byte [kbd_e0],1
        jmp     .eoi
.not_e0:cmp     al,0E1h
        je      .eoi
        mov     ah,[kbd_e0]
        mov     byte [kbd_e0],0
        mov     bl,al
        and     bl,7Fh
        or      ah,ah
        jz      .real
        cmp     bl,2Ah
        je      .eoi
        cmp     bl,36h
        je      .eoi
.real:  xor     bh,bh
        test    al,80h                    ; Bit 7 = 1 means key released
        jnz     .release
        cmp     byte [key_state+bx],0
        jne     .held
        mov     byte [key_press+bx],1
.held:  mov     byte [key_state+bx],1
        jmp     .eoi
.release:
        mov     byte [key_state+bx],0
.eoi:   mov     al,20h
        out     20h,al                    ; Send EOI to interrupt controller
        pop     ds
        pop     bx
        pop     ax
        iret

; Return 1 in AX if key is currently held
IsKeyDown:
        push    bp
        mov     bp,sp
        push    bx
        mov     bx,[bp+4]
        and     bx,7Fh
        mov     al,[key_state+bx]
        xor     ah,ah
        pop     bx
        pop     bp
        ret     2

; Return 1 in AX if key was just pressed
WasPressed:
        push    bp
        mov     bp,sp
        push    bx
        mov     bx,[bp+4]
        and     bx,7Fh
        xor     al,al
        xchg    al,[key_press+bx]         ; Atomic read+clear (safe from ISR)
        xor     ah,ah
        pop     bx
        pop     bp
        ret     2

ClearPresses:
        push    ax
        push    cx
        push    di
        push    es
        push    ds
        pop     es
        mov     di,key_press
        mov     cx,64
        xor     ax,ax
        cld
        rep     stosw
        pop     es
        pop     di
        pop     cx
        pop     ax
        ret

; INT 08h ISR: 30 Hz game clock, chain to BIOS
TimerHandler:
        push    ax
        push    ds
        push    cs
        pop     ds
        inc     word [tick_count]
        mov     ax,[chain_acc]
        add     ax,PIT_DIVISOR            ; Carry triggers 18.2 Hz BIOS chaining
        mov     [chain_acc],ax
        jc      .chain
        mov     al,20h
        out     20h,al
        pop     ds
        pop     ax
        iret
.chain: pop     ds
        pop     ax
        jmp     far [cs:old_tmr]          ; Chain to original BIOS timer ISR

; Save old INT 08h/09h and install our ISRs
InstallHandlers:
        push    ax
        push    bx
        push    cx
        push    dx
        push    di
        push    es
        push    ds
        pop     es
        mov     di,key_state
        mov     cx,128
        xor     ax,ax
        cld
        rep     stosw
        mov     [tick_count],ax
        mov     [frame_tick],ax
        mov     word [frame_ticks],1
        mov     [chain_acc],ax
        mov     [kbd_e0],al
        mov     ax,3509h                  ; DOS AH=35h: get old INT 09h vector
        int     21h
        mov     [old_kbd],bx
        mov     [old_kbd+2],es
        mov     dx,KeyboardHandler
        mov     ax,2509h                  ; DOS AH=25h: set new INT 09h vector
        int     21h
        mov     ax,3508h
        int     21h
        mov     [old_tmr],bx
        mov     [old_tmr+2],es
        mov     dx,TimerHandler
        mov     ax,2508h
        int     21h
        cli
        mov     al,36h
        out     43h,al                    ; PIT command port 43h (channel 0)
        mov     ax,PIT_DIVISOR
        out     40h,al                    ; Write timer divisor to PIT port 40h
        mov     al,ah
        out     40h,al
        sti
        mov     byte [handlers_on],1
        pop     es
        pop     di
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret

; Restore BIOS timer, keyboard, and buffer on exit
RestoreHandlers:
        cmp     byte [handlers_on],0
        LJE      .done
        push    ax
        push    dx
        push    ds
        push    es
        cli
        mov     al,36h
        out     43h,al
        xor     ax,ax
        out     40h,al
        out     40h,al
        sti
        lds     dx,[cs:old_tmr]
        mov     ax,2508h
        int     21h
        lds     dx,[cs:old_kbd]
        mov     ax,2509h
        int     21h
        push    cs
        pop     ds
        mov     ax,0040h
        mov     es,ax
        mov     ax,[es:001Ah]
        mov     [es:001Ch],ax             ; Clear BIOS key buffer on exit
        and     byte [es:0017h],0F0h
        and     byte [es:0096h],0FCh
        mov     byte [handlers_on],0
        pop     es
        pop     ds
        pop     dx
        pop     ax
.done:  ret

; Wait for next 30 Hz timer tick
WaitTick:
        push    ax
        push    bx
.wait:  mov     ax,[tick_count]
        cmp     ax,[frame_tick]
        je      .wait
        mov     bx,ax
        sub     ax,[frame_tick]
        mov     [frame_ticks],ax
        mov     [frame_tick],bx
        pop     bx
        pop     ax
        ret

; Get elapsed ticks since last frame
GetTicks:
        mov     ax,[frame_ticks]
        cmp     ax,MAX_CATCHUP
        jbe     .low
        mov     ax,MAX_CATCHUP
.low:   or      ax,ax
        jnz     .out
        mov     ax,1
.out:   ret

; Reset level timer to 300 seconds
ClockReset:
        push    ax
        mov     word [time_left],LEVEL_TIME
        mov     word [clock_sub],0
        mov     ax,[tick_count]
        mov     [clock_last],ax
        pop     ax
        ret

; Update 1-second level clock from timer ticks
ClockUpdate:
        push    bp
        mov     bp,sp
        push    bx
        push    dx
        mov     ax,[tick_count]
        mov     bx,ax
        sub     ax,[clock_last]
        mov     [clock_last],bx
        cmp     word [bp+4],0
        je      .out
        add     ax,[clock_sub]
        xor     dx,dx
        mov     bx,TICKS_PER_SEC
        div     bx
        mov     [clock_sub],dx
        cmp     ax,[time_left]
        jb      .take
        mov     word [time_left],0
        jmp     .out
.take:  sub     [time_left],ax
.out:   mov     ax,[time_left]
        pop     dx
        pop     bx
        pop     bp
        ret     2

; =====================================================================
; SECTION: Fixed-Point Math and Collision Helpers
; =====================================================================
; Save whole pixels into 24.8 fixed-point dword
SetFix:
        push    bp
        mov     bp,sp
        push    ax
        push    dx
        push    bx
        mov     bx,[bp+6]
        mov     ax,[bp+4]
        mov     dx,ax
        shl     ax,8                      ; 24.8 fixed-point: pixels * 256
        sar     dx,8
        mov     [bx],ax
        mov     [bx+2],dx
        pop     bx
        pop     dx
        pop     ax
        pop     bp
        ret     4

; Read whole pixel part from 24.8 dword
GetFix:
        push    bp
        mov     bp,sp
        push    bx
        mov     bx,[bp+4]
        mov     ax,[bx+1]                 ; Middle 16 bits = whole pixels (no jitter)
        pop     bx
        pop     bp
        ret     2

; Add 8.8 signed velocity to 24.8 position
AddFix:
        push    bp
        mov     bp,sp
        push    ax
        push    dx
        push    bx
        mov     bx,[bp+6]
        mov     ax,[bp+4]
        cwd
        add     [bx],ax
        adc     [bx+2],dx                 ; 32-bit add with carry into high word
        pop     bx
        pop     dx
        pop     ax
        pop     bp
        ret     4

; Get map array offset: row * 60 + col
MapIndex:
        push    bp
        mov     bp,sp
        push    dx
        mov     ax,[bp+4]
        mov     dx,ax
        shl     ax,6
        shl     dx,2
        sub     ax,dx
        add     ax,[bp+6]
        pop     dx
        pop     bp
        ret     4

; Return 1 if tile at (px, py) is solid
SolidAt:
        push    bp
        mov     bp,sp
        push    bx
        push    word [bp+6]
        push    word [bp+4]
        call    GetTile
        mov     bx,ax
        mov     al,[solid_tab+bx]
        xor     ah,ah
        pop     bx
        pop     bp
        ret     4

; Check if any solid tile lies on a vertical line
ColumnSolid:
        push    bp
        mov     bp,sp
        push    bx
        push    cx
        mov     bx,[bp+6]
        mov     cx,bx
        add     cx,[bp+4]
        dec     cx
.loop:  cmp     bx,cx
        jle     .probe
        mov     bx,cx
.probe: push    word [bp+8]
        push    bx
        call    SolidAt
        or      ax,ax
        jnz     .out
        cmp     bx,cx
        jge     .out
        add     bx,8
        jmp     .loop
.out:   pop     cx
        pop     bx
        pop     bp
        ret     6

; Return 1 if two boxes overlap (AABB collision)
RectOverlap:
        push    bp
        mov     bp,sp
        mov     ax,[bp+10]
        add     ax,[bp+6]
        cmp     [bp+18],ax
        jge     .no
        mov     ax,[bp+18]
        add     ax,[bp+14]
        cmp     [bp+10],ax
        jge     .no
        mov     ax,[bp+8]
        add     ax,[bp+4]
        cmp     [bp+16],ax
        jge     .no
        mov     ax,[bp+16]
        add     ax,[bp+12]
        cmp     [bp+8],ax
        jge     .no
        mov     ax,1
        jmp     .out
.no:    xor     ax,ax
.out:   pop     bp
        ret     16

; Check if Mario is stomping enemy from above
IsStomp:
        push    bp
        mov     bp,sp
        push    bx
        xor     ax,ax
        cmp     word [bp+4],0
        jle     .out
        mov     bx,[bp+6]
        add     bx,TILE_SIZE/2            ; Stomp if feet were in enemy upper half
        cmp     [bp+8],bx
        jg      .out
        mov     ax,1
.out:   pop     bx
        pop     bp
        ret     6

; Return 16 (Small Mario) or 32 (Super Mario)
HeroHeight:
        mov     ax,TILE_SIZE
        cmp     byte [hero_form],0
        je      .out
        mov     ax,2*TILE_SIZE
.out:   ret

; =====================================================================
; SECTION: Score, Coins, and Lives
; =====================================================================
; Add points to 32-bit score (max 999,999)
AddScore:
        push    bp
        mov     bp,sp
        push    ax
        mov     ax,[bp+4]
        add     [score],ax
        adc     word [score+2],0          ; 32-bit score carry (up to 999,999)
        cmp     word [score+2],MAX_SCORE>>16
        jb      .ok
        ja      .clamp
        cmp     word [score],MAX_SCORE&0FFFFh
        jbe     .ok
.clamp: mov     word [score],MAX_SCORE&0FFFFh
        mov     word [score+2],MAX_SCORE>>16
.ok:    pop     ax
        pop     bp
        ret     2

; Add 1 life (max 99) and play 1-UP sound
AddLife:
        cmp     word [lives],MAX_LIVES
        jae     .out
        inc     word [lives]
        push    SND_1UP
        call    PlaySound
.out:   ret

; Add 1 coin; 100 coins give 1 extra life
AddCoin:
        push    SND_COIN
        call    PlaySound
        inc     word [coins]
        cmp     word [coins],100          ; 100 coins = reset to 0 + 1 extra life
        jb      .out
        mov     word [coins],0
        call    AddLife
.out:   ret

; Give stomp chain points (100..8000, then 1-UP)
StompScore:
        push    bx
        push    SND_STOMP
        call    PlaySound
        mov     bx,[hero_chain]
        cmp     bx,10
        jae     .oneup
        shl     bx,1
        push    word [chain_tab+bx]
        call    AddScore
        jmp     .count
.oneup: call    AddLife
.count: cmp     word [hero_chain],255
        jae     .out
        inc     word [hero_chain]
.out:   pop     bx
        ret

; =====================================================================
; SECTION: Mario Physics and Tile Collision
; =====================================================================
; Handle Mario walk, run, jump, and gravity
UpdateHero:
        pusha
        push    hero_y
        call    GetFix
        mov     bx,ax
        call    HeroHeight
        add     ax,bx
        mov     [hero_prev_feet],ax
        push    SC_RIGHT
        call    IsKeyDown
        mov     si,ax
        push    SC_LEFT
        call    IsKeyDown
        sub     si,ax
        mov     di,MAX_WALK
        push    SC_LSHIFT
        call    IsKeyDown
        or      ax,ax
        jz      .limit_set
        mov     di,MAX_RUN
.limit_set:
        mov     ax,[hero_vx]
        cmp     si,0
        LJE      .friction
        jl      .left
        mov     byte [hero_face],0
        cmp     ax,0
        jl      .r_brake
        cmp     ax,di
        jg      .r_over
        add     ax,WALK_ACCEL
        cmp     ax,di
        LJLE     .store
        mov     ax,di
        jmp     near .store
.r_over:sub     ax,FRICTION
        cmp     ax,di
        LJGE     .store
        mov     ax,di
        jmp     near .store
.r_brake:
        add     ax,BRAKE_ACCEL
        jmp     .store
.left:  mov     byte [hero_face],1
        mov     bx,di
        neg     bx
        cmp     ax,0
        jg      .l_brake
        cmp     ax,bx
        jl      .l_over
        sub     ax,WALK_ACCEL
        cmp     ax,bx
        jge     .store
        mov     ax,bx
        jmp     .store
.l_over:add     ax,FRICTION
        cmp     ax,bx
        jle     .store
        mov     ax,bx
        jmp     .store
.l_brake:
        sub     ax,BRAKE_ACCEL
        jmp     .store
.friction:
        cmp     ax,0
        je      .store
        jl      .fr_neg
        sub     ax,FRICTION
        jge     .store
        xor     ax,ax
        jmp     .store
.fr_neg:add     ax,FRICTION
        jle     .store
        xor     ax,ax
.store: mov     [hero_vx],ax
        push    SC_SPACE
        call    IsKeyDown
        mov     bl,al
        cmp     byte [hero_ground],0      ; Jump only from ground (no double jump)
        je      .no_start
        or      bl,bl
        jz      .no_start
        cmp     byte [hero_jprev],0
        jne     .no_start
        mov     word [hero_vy],JUMP_START
        mov     byte [hero_ground],0
        push    SND_JUMP
        call    PlaySound
        jmp     .jump_done
.no_start:
        or      bl,bl
        jnz     .jump_done
        mov     ax,[hero_vy]
        cmp     ax,0
        jge     .jump_done
        cmp     ax,JUMP_CUT
        jge     .jump_done
        mov     word [hero_vy],JUMP_CUT   ; Short hop if Space released early
.jump_done:
        mov     [hero_jprev],bl
        mov     ax,[hero_vy]
        mov     [hero_vy_old],ax
        add     ax,GRAVITY
        cmp     ax,MAX_FALL
        jle     .grav_ok
        mov     ax,MAX_FALL
.grav_ok:
        mov     [hero_vy],ax
        call    HeroMoveX
        call    HeroMoveY
        popa
        ret

; Move Mario left/right and stop at walls
HeroMoveX:
        pusha
        push    hero_x
        push    word [hero_vx]
        call    AddFix
        cmp     word [hero_vx],0
        LJE      .done
        push    hero_x
        call    GetFix
        mov     bx,ax
        push    hero_y
        call    GetFix
        mov     dx,ax
        call    HeroHeight
        mov     cx,ax
        cmp     word [hero_vx],0
        jl      .left
        mov     si,bx
        add     si,HERO_BOX_X+HERO_BOX_W-1
        push    si
        push    dx
        push    cx
        call    ColumnSolid
        or      ax,ax
        jz      .done
        and     si,0FFF0h                 ; Snap to 16-pixel tile edge
        sub     si,HERO_BOX_X+HERO_BOX_W
        push    hero_x
        push    si
        call    SetFix
        mov     word [hero_vx],0
        jmp     .done
.left:  mov     si,bx
        add     si,HERO_BOX_X
        push    si
        push    dx
        push    cx
        call    ColumnSolid
        or      ax,ax
        jz      .done
        and     si,0FFF0h
        add     si,TILE_SIZE-HERO_BOX_X
        push    hero_x
        push    si
        call    SetFix
        mov     word [hero_vx],0
.done:  popa
        ret

; Move Mario up/down, land on floor, or hit blocks
HeroMoveY:
        pusha
        mov     byte [hero_ground],0
        mov     ax,[hero_vy_old]
        add     ax,[hero_vy]
        sar     ax,1                      ; Average velocity for exact 3.8-tile jump
        push    hero_y
        push    ax
        call    AddFix
        push    hero_x
        call    GetFix
        mov     bx,ax
        push    hero_y
        call    GetFix
        mov     dx,ax
        call    HeroHeight
        mov     cx,ax
        mov     ax,[hero_vy_old]
        add     ax,[hero_vy]
        sar     ax,1
        cmp     ax,0
        LJL     .rising
        mov     si,dx
        add     si,cx
        mov     ax,bx
        add     ax,HERO_BOX_X
        push    ax
        push    si
        call    SolidAt
        or      ax,ax
        jnz     .land
        mov     ax,bx
        add     ax,HERO_BOX_X+HERO_BOX_W-1
        push    ax
        push    si
        call    SolidAt
        or      ax,ax
        LJZ      .done
.land:  and     si,0FFF0h
        sub     si,cx
        push    hero_y
        push    si
        call    SetFix
        mov     word [hero_vy],0
        mov     byte [hero_ground],1
        mov     word [hero_chain],0
        jmp     near .done
.rising:mov     ax,bx
        add     ax,HERO_BOX_X
        push    ax
        push    dx
        call    SolidAt
        mov     di,ax
        mov     ax,bx
        add     ax,HERO_BOX_X+HERO_BOX_W-1
        push    ax
        push    dx
        call    SolidAt
        or      di,ax
        mov     ax,bx
        add     ax,TILE_SIZE/2
        push    ax
        push    dx
        call    SolidAt
        mov     si,ax
        or      di,ax
        jz      .done
        mov     ax,dx
        and     ax,0FFF0h
        add     ax,TILE_SIZE
        push    hero_y
        push    ax
        call    SetFix
        mov     word [hero_vy],0
        or      si,si
        jz      .done
        mov     ax,bx
        add     ax,TILE_SIZE/2
        shr     ax,4
        push    ax
        mov     ax,dx
        shr     ax,4
        push    ax
        call    HitBlock
.done:  popa
        ret

; =====================================================================
; SECTION: Blocks, Coins, Power-ups, and Damage
; =====================================================================
; Handle brick break, coin block, or mushroom block
HitBlock:
        push    bp
        mov     bp,sp
        pusha
        push    word [bp+6]
        push    word [bp+4]
        call    MapIndex
        mov     bx,ax
        mov     al,[level_work+bx]
        cmp     al,TILE_BRICK
        je      .brick
        cmp     al,TILE_Q_COIN
        je      .qcoin
        cmp     al,TILE_Q_MUSH
        je      .qmush
        jmp     .done
.brick: cmp     byte [hero_form],0
        jne     .break
        push    SND_BUMP
        call    PlaySound
        jmp     .done
.break: mov     byte [level_work+bx],TILE_SKY
        push    SND_BREAK
        call    PlaySound
        push    50
        call    AddScore
        jmp     .done
.qcoin: mov     byte [level_work+bx],TILE_EMPTY
        push    200
        call    AddScore
        call    AddCoin
        jmp     .done
.qmush: mov     byte [level_work+bx],TILE_EMPTY
        mov     ax,[bp+6]
        shl     ax,4
        mov     cx,[bp+4]
        dec     cx
        shl     cx,4
        push    ax
        push    cx
        call    SpawnMushroom
        push    SND_SPROUT
        call    PlaySound
.done:  popa
        pop     bp
        ret     4

; Put a new moving mushroom in entity table
SpawnMushroom:
        push    bp
        mov     bp,sp
        pusha
        mov     si,ent_table
        mov     cx,ENT_MAX
.find:  cmp     byte [si+E_TYPE],T_NONE
        je      .got
        add     si,E_SIZE
        loop    .find
        jmp     .done
.got:   mov     byte [si+E_TYPE],T_MUSH
        mov     byte [si+E_STATE],ST_WALK
        mov     word [si+E_VY],0
        mov     word [si+E_TIMER],0
        mov     byte [si+E_DIR],0
        mov     byte [si+E_FLAGS],0
        lea     ax,[si+E_X]
        push    ax
        push    word [bp+6]
        call    SetFix
        lea     ax,[si+E_Y]
        push    ax
        push    word [bp+4]
        call    SetFix
.done:  popa
        pop     bp
        ret     4

FindHeroCell:
        push    bp
        mov     bp,sp
        push    bx
        push    cx
        push    dx
        push    si
        push    di
        sub     sp,6
        push    hero_x
        call    GetFix
        mov     bx,ax
        push    hero_y
        call    GetFix
        mov     dx,ax
        call    HeroHeight
        mov     cx,ax
        mov     ax,bx
        add     ax,HERO_BOX_X+HERO_BOX_W-1
        shr     ax,4
        mov     [bp-12],ax
        mov     ax,dx
        add     ax,cx
        dec     ax
        cmp     ax,0
        LJL      .none
        shr     ax,4
        mov     [bp-14],ax
        mov     ax,dx
        cmp     ax,0
        jge     .row0
        xor     ax,ax
.row0:  shr     ax,4
        mov     [bp-16],ax
        mov     si,bx
        add     si,HERO_BOX_X
        cmp     si,0
        jge     .col0
        xor     si,si
.col0:  shr     si,4
.col:   cmp     si,[bp-12]
        jg      .none
        cmp     si,MAP_W
        jge     .none
        mov     di,[bp-16]
.row:   cmp     di,[bp-14]
        jg      .next_col
        cmp     di,MAP_H
        jge     .next_col
        push    si
        push    di
        call    MapIndex
        mov     bx,ax
        mov     al,[level_work+bx]
        cmp     al,[bp+4]
        je      .found
        inc     di
        jmp     .row
.next_col:
        inc     si
        jmp     .col
.found: mov     ax,bx
        jmp     .out
.none:  mov     ax,0FFFFh
.out:   add     sp,6
        pop     di
        pop     si
        pop     dx
        pop     cx
        pop     bx
        pop     bp
        ret     2

; Collect map coins touching Mario (+200 each)
CollectCoins:
        push    ax
        push    bx
.again: push    TILE_COIN
        call    FindHeroCell
        cmp     ax,0FFFFh
        je      .out
        mov     bx,ax
        mov     byte [level_work+bx],TILE_SKY
        push    200
        call    AddScore
        call    AddCoin
        jmp     .again
.out:   pop     bx
        pop     ax
        ret

; Check flag pole touch and give height-based points
CheckFlag:
        push    ax
        push    bx
        cmp     byte [hero_won],0
        jne     .out
        push    TILE_FLAG
        call    FindHeroCell
        cmp     ax,0FFFFh
        je      .out
        mov     byte [hero_won],1
        push    hero_y
        call    GetFix
        mov     bx,ax
        call    HeroHeight
        add     ax,bx
        dec     ax
        shr     ax,4
        sub     ax,2
        jge     .low_ok
        xor     ax,ax
.low_ok:cmp     ax,6
        jle     .high_ok
        mov     ax,6
.high_ok:
        shl     ax,1
        mov     bx,ax
        push    word [flag_tab+bx]        ; Score by flag height (100 to 5000)
        call    AddScore
.out:   pop     bx
        pop     ax
        ret

; Shrink Super Mario (2s blink) or kill Small Mario
HurtHero:
        cmp     word [hero_invuln],0
        jne     .out
        cmp     byte [hero_hp],2
        jne     .die
        mov     byte [hero_hp],1
        mov     byte [hero_form],0
        push    hero_y
        push    TILE_SIZE<<8              ; Shift y down 16px so feet stay fixed
        call    AddFix
        mov     word [hero_invuln],INVULN_TICKS
        push    SND_HURT
        call    PlaySound
        jmp     .out
.die:   cmp     byte [hero_dead],0
        jne     .out
        mov     byte [hero_dead],1
.out:   ret

; Bounce Mario up after stomping an enemy
StompBounce:
        push    bp
        mov     bp,sp
        push    ax
        push    SC_SPACE
        call    IsKeyDown
        mov     word [hero_vy],STOMP_BOUNCE
        or      ax,ax
        jz      .low
        mov     word [hero_vy],STOMP_BOUNCE_HI
.low:   mov     byte [hero_ground],0
        call    HeroHeight
        neg     ax
        add     ax,[bp+4]
        push    hero_y
        push    ax
        call    SetFix
        pop     ax
        pop     bp
        ret     2

; =====================================================================
; SECTION: Enemies (Goomba, Koopa) and Shells AI
; =====================================================================
; Move enemy/item horizontally and turn at walls/edges
EntityStep:
        push    bp
        mov     bp,sp
        pusha
        mov     si,[bp+8]
        mov     bx,[bp+6]
        cmp     byte [si+E_DIR],0
        je      .go
        neg     bx
.go:    lea     ax,[si+E_X]
        push    ax
        push    bx
        call    AddFix
        lea     ax,[si+E_X]
        push    ax
        call    GetFix
        mov     di,ax
        lea     ax,[si+E_Y]
        push    ax
        call    GetFix
        mov     dx,ax
        cmp     byte [si+E_DIR],0
        jne     .edge_set
        add     di,TILE_SIZE-1
.edge_set:
        push    di
        push    dx
        push    TILE_SIZE
        call    ColumnSolid
        or      ax,ax
        jz      .no_wall
        and     di,0FFF0h
        cmp     byte [si+E_DIR],0
        jne     .snap_left
        sub     di,TILE_SIZE
        jmp     .snap
.snap_left:
        add     di,TILE_SIZE
.snap:  lea     ax,[si+E_X]
        push    ax
        push    di
        call    SetFix
        xor     byte [si+E_DIR],1         ; Reverse direction (0=right, 1=left)
        jmp     near .done
.no_wall:
        test    word [bp+4],1             ; EDGE flag: Koopa turns at ledges
        jz      .no_edge
        test    byte [si+E_FLAGS],1
        jz      .no_edge
        mov     ax,dx
        add     ax,TILE_SIZE
        push    di
        push    ax
        call    SolidAt
        or      ax,ax
        jnz     .no_edge
        neg     bx
        lea     ax,[si+E_X]
        push    ax
        push    bx
        call    AddFix
        xor     byte [si+E_DIR],1
        jmp     .done
.no_edge:
        test    word [bp+4],2
        jz      .done
        push    si
        call    BumpCheck
        or      ax,ax
        jz      .done
        neg     bx
        lea     ax,[si+E_X]
        push    ax
        push    bx
        call    AddFix
        xor     byte [si+E_DIR],1
.done:  popa
        pop     bp
        ret     6

; Apply gravity to enemy/item and land on floor
EntityFall:
        push    bp
        mov     bp,sp
        pusha
        mov     si,[bp+4]
        mov     ax,[si+E_VY]
        add     ax,GRAVITY
        cmp     ax,MAX_FALL
        jle     .g_ok
        mov     ax,MAX_FALL
.g_ok:  mov     [si+E_VY],ax
        lea     bx,[si+E_Y]
        push    bx
        push    ax
        call    AddFix
        and     byte [si+E_FLAGS],0FEh
        lea     ax,[si+E_X]
        push    ax
        call    GetFix
        mov     cx,ax
        push    bx
        call    GetFix
        mov     di,ax
        add     di,TILE_SIZE
        mov     ax,cx
        inc     ax
        push    ax
        push    di
        call    SolidAt
        or      ax,ax
        jnz     .land
        mov     ax,cx
        add     ax,TILE_SIZE-2
        push    ax
        push    di
        call    SolidAt
        or      ax,ax
        jz      .done
.land:  and     di,0FFF0h
        sub     di,TILE_SIZE
        push    bx
        push    di
        call    SetFix
        mov     word [si+E_VY],0
        or      byte [si+E_FLAGS],1
.done:  popa
        pop     bp
        ret     2

BumpCheck:
        push    bp
        mov     bp,sp
        push    bx
        push    cx
        push    dx
        push    si
        push    di
        mov     si,[bp+4]
        lea     ax,[si+E_X]
        push    ax
        call    GetFix
        mov     bx,ax
        lea     ax,[si+E_Y]
        push    ax
        call    GetFix
        mov     dx,ax
        mov     di,ent_table
        mov     cx,ENT_MAX
.next:  cmp     di,si
        je      .skip
        mov     al,[di+E_TYPE]
        cmp     al,T_GOOMBA
        je      .chk
        cmp     al,T_KOOPA
        jne     .skip
.chk:   cmp     byte [di+E_STATE],ST_WALK
        jne     .skip
        push    bx
        push    dx
        push    TILE_SIZE
        push    TILE_SIZE
        lea     ax,[di+E_X]
        push    ax
        call    GetFix
        push    ax
        lea     ax,[di+E_Y]
        push    ax
        call    GetFix
        push    ax
        push    TILE_SIZE
        push    TILE_SIZE
        call    RectOverlap
        or      ax,ax
        jnz     .out
.skip:  add     di,E_SIZE
        LLOOP   .next
        xor     ax,ax
.out:   pop     di
        pop     si
        pop     dx
        pop     cx
        pop     bx
        pop     bp
        ret     2

; Sliding shell kills walking enemies (+500)
ShellHits:
        push    bp
        mov     bp,sp
        pusha
        mov     si,[bp+4]
        lea     ax,[si+E_X]
        push    ax
        call    GetFix
        mov     bx,ax
        lea     ax,[si+E_Y]
        push    ax
        call    GetFix
        mov     dx,ax
        mov     di,ent_table
        mov     cx,ENT_MAX
.next:  cmp     di,si
        je      .skip
        mov     al,[di+E_TYPE]
        cmp     al,T_GOOMBA
        je      .chk
        cmp     al,T_KOOPA
        jne     .skip
.chk:   cmp     byte [di+E_STATE],ST_WALK
        jne     .skip
        push    bx
        push    dx
        push    TILE_SIZE
        push    TILE_SIZE
        lea     ax,[di+E_X]
        push    ax
        call    GetFix
        push    ax
        lea     ax,[di+E_Y]
        push    ax
        call    GetFix
        push    ax
        push    TILE_SIZE
        push    TILE_SIZE
        call    RectOverlap
        or      ax,ax
        jz      .skip
        mov     byte [di+E_TYPE],T_NONE
        push    500
        call    AddScore
.skip:  add     di,E_SIZE
        LLOOP   .next
        popa
        pop     bp
        ret     2

; Update AI for one active enemy/shell/mushroom
UpdateOne:
        push    bp
        mov     bp,sp
        pusha
        mov     si,[bp+4]
        lea     ax,[si+E_X]
        push    ax
        call    GetFix
        sub     ax,[camera_x]
        cmp     ax,-2*TILE_SIZE
        LJL      .remove
        mov     bx,ax
        lea     ax,[si+E_Y]
        push    ax
        call    GetFix
        cmp     ax,SCREEN_H
        LJGE     .remove
        mov     al,[si+E_TYPE]
        cmp     al,T_GOOMBA
        je      .goomba
        cmp     al,T_KOOPA
        LJE      .koopa
        cmp     al,T_SHELL
        LJE      .shell
        push    si
        push    MUSH_SPEED
        push    0
        call    EntityStep
        push    si
        call    EntityFall
        jmp     near .done
.goomba:cmp     byte [si+E_STATE],ST_WAIT
        jne     .g_awake
        cmp     bx,SCREEN_W+TILE_SIZE
        LJGE     .done
        mov     byte [si+E_STATE],ST_WALK
.g_awake:
        cmp     byte [si+E_STATE],ST_FLAT
        jne     .g_walk
        dec     word [si+E_TIMER]
        LJNZ     .done
        jmp     near .remove
.g_walk:push    si
        push    GOOMBA_SPEED
        push    2
        call    EntityStep
        push    si
        call    EntityFall
        jmp     .done
.koopa: cmp     byte [si+E_STATE],ST_WAIT
        jne     .k_walk
        cmp     bx,SCREEN_W+TILE_SIZE
        jge     .done
        mov     byte [si+E_STATE],ST_WALK
.k_walk:push    si
        push    KOOPA_SPEED
        push    3
        call    EntityStep
        push    si
        call    EntityFall
        jmp     .done
.shell: cmp     word [si+E_TIMER],0
        je      .s_ready
        dec     word [si+E_TIMER]
.s_ready:
        cmp     byte [si+E_STATE],ST_SLIDE
        jne     .s_fall
        push    si
        push    SHELL_SPEED
        push    0
        call    EntityStep
        push    si
        call    ShellHits
.s_fall:push    si
        call    EntityFall
        jmp     .done
.remove:mov     byte [si+E_TYPE],T_NONE
.done:  popa
        pop     bp
        ret     2

UpdateEntities:
        pusha
        mov     si,ent_table
        mov     cx,ENT_MAX
.next:  cmp     byte [si+E_TYPE],T_NONE
        je      .skip
        push    si
        call    UpdateOne
.skip:  add     si,E_SIZE
        loop    .next
        popa
        ret

; Handle Mario collision with enemies/shells/mushrooms
ResolveEntities:
        push    bp
        mov     bp,sp
        pusha
        sub     sp,6
        push    hero_x
        call    GetFix
        add     ax,HERO_BOX_X
        mov     [bp-18],ax
        push    hero_y
        call    GetFix
        mov     [bp-20],ax
        call    HeroHeight
        mov     [bp-22],ax
        mov     si,ent_table
        mov     cx,ENT_MAX
.next:  mov     al,[si+E_TYPE]
        cmp     al,T_NONE
        LJE      .skip
        cmp     al,T_SHELL
        jae     .active
        cmp     byte [si+E_STATE],ST_WALK
        LJNE     .skip
.active:lea     ax,[si+E_X]
        push    ax
        call    GetFix
        mov     bx,ax
        lea     ax,[si+E_Y]
        push    ax
        call    GetFix
        mov     dx,ax
        push    word [bp-18]
        push    word [bp-20]
        push    HERO_BOX_W
        push    word [bp-22]
        push    bx
        push    dx
        push    TILE_SIZE
        push    TILE_SIZE
        call    RectOverlap
        or      ax,ax
        LJZ      .skip
        mov     al,[si+E_TYPE]
        cmp     al,T_MUSH
        LJE      .mush
        cmp     al,T_SHELL
        je      .shell
        push    word [hero_prev_feet]
        push    dx
        push    word [hero_vy]
        call    IsStomp
        or      ax,ax
        jz      .hurt
        cmp     byte [si+E_TYPE],T_GOOMBA
        jne     .koopa
        mov     byte [si+E_STATE],ST_FLAT
        mov     word [si+E_TIMER],FLAT_TICKS
        mov     word [si+E_VY],0
        jmp     .stomped
.koopa: mov     byte [si+E_TYPE],T_SHELL
        mov     byte [si+E_STATE],ST_STILL
        mov     word [si+E_TIMER],KICK_GRACE  ; 8-frame grace after shell kick
.stomped:
        call    StompScore
        push    dx
        call    StompBounce
        jmp     near .skip
.hurt:  call    HurtHero
        jmp     near .skip
.shell: cmp     word [si+E_TIMER],0
        LJNE     .skip
        cmp     byte [si+E_STATE],ST_SLIDE
        je      .sliding
        push    400
        call    AddScore
        push    SND_KICK
        call    PlaySound
        mov     byte [si+E_STATE],ST_SLIDE
        mov     word [si+E_TIMER],KICK_GRACE
        mov     byte [si+E_DIR],0
        mov     ax,[bp-18]
        add     ax,HERO_BOX_W/2
        mov     di,bx
        add     di,TILE_SIZE/2
        cmp     ax,di
        LJL      .skip
        mov     byte [si+E_DIR],1
        jmp     near .skip
.sliding:
        push    word [hero_prev_feet]
        push    dx
        push    word [hero_vy]
        call    IsStomp
        or      ax,ax
        LJZ      .hurt
        mov     byte [si+E_STATE],ST_STILL
        mov     word [si+E_TIMER],KICK_GRACE
        call    StompScore
        push    dx
        call    StompBounce
        jmp     near .skip
.mush:  push    1000
        call    AddScore
        push    SND_POWERUP
        call    PlaySound
        mov     byte [si+E_TYPE],T_NONE
        cmp     byte [hero_form],0
        jne     .skip
        mov     byte [hero_form],1
        mov     byte [hero_hp],2
        push    hero_y
        push    -(TILE_SIZE<<8)           ; Shift y up 16px when growing to Super
        call    AddFix
.skip:  add     si,E_SIZE
        dec     cx
        jz      .done
        jmp     .next
.done:  add     sp,6
        popa
        pop     bp
        ret

; =====================================================================
; SECTION: Level Reset and Frame Game Rules
; =====================================================================
ResetEntities:
        pusha
        push    es
        push    ds
        pop     es
        mov     di,ent_table
        mov     cx,ENT_MAX*E_SIZE/2
        xor     ax,ax
        cld
        rep     stosw
        mov     si,enemy_init
        mov     di,ent_table
        mov     cx,ENEMY_COUNT
.next:  mov     al,[si]
        mov     [di+E_TYPE],al
        mov     al,[si+1]
        mov     [di+E_STATE],al
        mov     al,[si+6]
        mov     [di+E_DIR],al
        lea     ax,[di+E_X]
        push    ax
        push    word [si+2]
        call    SetFix
        lea     ax,[di+E_Y]
        push    ax
        push    word [si+4]
        call    SetFix
        add     si,8
        add     di,E_SIZE
        loop    .next
        pop     es
        popa
        ret

ResetHero:
        push    ax
        push    hero_x
        push    HERO_START_X
        call    SetFix
        push    hero_y
        push    HERO_START_Y
        call    SetFix
        xor     ax,ax
        mov     [hero_vx],ax
        mov     [hero_vy],ax
        mov     [hero_vy_old],ax
        mov     [hero_invuln],ax
        mov     [hero_chain],ax
        mov     [hero_ground],al
        mov     [hero_form],al
        mov     [hero_jprev],al
        mov     [hero_dead],al
        mov     [hero_won],al
        mov     [hero_face],al
        mov     byte [hero_hp],1
        pop     ax
        ret

; Reset map, enemies, Mario, camera, and clock
ResetLevel:
        call    ResetMap
        call    ResetEntities
        call    ResetHero
        mov     word [camera_x],0
        call    ClockReset
        ret

; Start fresh game: 0 score, 0 coins, 3 lives
NewGame:
        mov     byte [new_hi],0
        mov     word [score],0
        mov     word [score+2],0
        mov     word [coins],0
        mov     word [lives],START_LIVES
        call    ResetLevel
        ret

; Check pit fall death or time-out death
CheckHeroState:
        push    ax
        cmp     byte [hero_dead],0
        jne     .out
        push    hero_y
        call    GetFix
        cmp     ax,MAP_H*TILE_SIZE        ; Below map (y >= 192) = pit death
        jl      .time
        mov     byte [hero_dead],2
        jmp     .out
.time:  cmp     byte [hero_won],0
        jne     .out
        cmp     word [time_left],0        ; Clock at 0 = timeout death
        jne     .out
        mov     byte [hero_dead],3
.out:   pop     ax
        ret

; Run one frame of game rules in order
GameLogic:
        pusha
        cmp     byte [hero_dead],0
        LJNE     .frozen
        cmp     byte [hero_won],0
        jne     .frozen
        call    UpdateHero
        call    UpdateEntities
        call    ResolveEntities
        push    1
        call    ClockUpdate
        cmp     word [hero_invuln],0
        je      .no_inv
        dec     word [hero_invuln]
.no_inv:call    CollectCoins
        call    CheckFlag
        call    CheckHeroState
        push    hero_x
        call    GetFix
        mov     bx,ax
        push    bx
        call    UpdateCamera
        cmp     ax,bx
        je      .done
        push    hero_x
        push    ax
        call    SetFix
        mov     word [hero_vx],0
        jmp     .done
.frozen:push    0
        call    ClockUpdate
.done:  popa
        ret

; =====================================================================
; SECTION: HUD, Bitmap Font, and Scene Drawing
; =====================================================================
; Draw one 8x8 bitmap font character
DrawChar:
        push    bp
        mov     bp,sp
        pusha
        cld
        mov     al,[bp+6]
        xor     bx,bx
.find:  cmp     al,[font_chars+bx]
        je      .found
        inc     bx
        cmp     bx,FONT_COUNT
        jb      .find
        xor     bx,bx
.found: shl     bx,3
        lea     si,[font_data+bx]
        mov     di,[bp+8]
        mov     cx,8
.row:   lodsb
        or      al,al
        jz      .blank
        mov     dl,al
        xor     bx,bx
.col:   test    dl,80h
        jz      .dark
        mov     ax,[bp+10]
        add     ax,bx
        push    ax
        push    di
        push    word [bp+4]
        call    PutPixel
.dark:  shl     dl,1
        inc     bx
        cmp     bx,8
        jb      .col
.blank: inc     di
        loop    .row
        popa
        pop     bp
        ret     8

DrawText:
        push    bp
        mov     bp,sp
        pusha
        mov     si,[bp+6]
        mov     bx,[bp+10]
.ch:    mov     al,[si]
        or      al,al
        jz      .done
        xor     ah,ah
        push    bx
        push    word [bp+8]
        push    ax
        push    word [bp+4]
        call    DrawChar
        add     bx,8
        inc     si
        jmp     .ch
.done:  popa
        pop     bp
        ret     8

; Draw 32-bit number with leading zeros using stack
DrawNumber:
        push    bp
        mov     bp,sp
        pusha
        mov     cx,[bp+6]
        mov     bx,10
.div:   xor     dx,dx
        mov     ax,[bp+8]
        div     bx                        ; Divide by 10; remainder DX is digit
        mov     [bp+8],ax
        mov     ax,[bp+10]
        div     bx
        mov     [bp+10],ax
        push    dx                        ; Push digits to pop in correct order
        loop    .div
        mov     cx,[bp+6]
        mov     si,[bp+14]
.draw:  pop     ax
        add     al,'0'
        xor     ah,ah
        push    si
        push    word [bp+12]
        push    ax
        push    word [bp+4]
        call    DrawChar
        add     si,8
        loop    .draw
        popa
        pop     bp
        ret     12
%macro  TEXT 4
        push    %1
        push    %2
        push    %3
        push    %4
        call    DrawText
%endmacro
%macro  NUMBER 6
        push    %1
        push    %2
        push    %3
        push    %4
        push    %5
        push    %6
        call    DrawNumber
%endmacro

HudChanged:
        push    bx
        push    si
        xor     bx,bx
        mov     si,hud_key
        mov     ax,[score]
        call    .cmp
        mov     ax,[score+2]
        call    .cmp
        mov     ax,[coins]
        call    .cmp
        mov     ax,[time_left]
        call    .cmp
        mov     ax,[lives]
        call    .cmp
        mov     al,[hero_hp]
        xor     ah,ah
        call    .cmp
        mov     ax,bx
        pop     si
        pop     bx
        ret
.cmp:   cmp     ax,[si]
        je      .same
        mov     [si],ax
        mov     bx,1
.same:  add     si,2
        ret

; Copy cached HUD bar (redraw only if values changed)
DrawHUD:
        pusha
        push    ds
        push    es
        call    HudChanged
        or      ax,ax
        jz      .blit
        push    word [draw_seg]
        mov     ax,[hud_seg]
        mov     [draw_seg],ax
        call    DrawHUDBar
        pop     word [draw_seg]
.blit:  mov     es,[draw_seg]
        mov     ax,[hud_seg]
        mov     ds,ax
        xor     si,si
        xor     di,di
        mov     cx,(SCREEN_W*16)/2
        cld
        rep     movsw
        pop     es
        pop     ds
        popa
        ret

DrawHUDBar:
        pusha
        FILL    0,0,SCREEN_W,16,COL_BLACK
        TEXT    8,0,hud_score,COL_TEXT
        NUMBER  8,8,word [score],word [score+2],6,COL_COIN
        TEXT    88,0,hud_coins,COL_TEXT
        TEXT    88,8,hud_x,COL_COIN
        NUMBER  96,8,word [coins],0,2,COL_COIN
        TEXT    144,0,hud_world,COL_TEXT
        TEXT    144,8,hud_level,COL_COIN
        TEXT    192,0,hud_time,COL_TEXT
        NUMBER  192,8,word [time_left],0,3,COL_COIN
        TEXT    232,0,hud_lives,COL_TEXT
        TEXT    232,8,hud_x,COL_COIN
        NUMBER  240,8,word [lives],0,2,COL_COIN
        push    280
        push    4
        push    '#'
        push    COL_HERO
        call    DrawChar
        push    296
        push    4
        mov     ax,'@'
        mov     bx,COL_EMPTY
        cmp     byte [hero_hp],2
        jb      .empty
        mov     ax,'#'
        mov     bx,COL_HERO
.empty: push    ax
        push    bx
        call    DrawChar
        popa
        ret

DrawEntities:
        pusha
        mov     si,ent_table
        mov     cx,ENT_MAX
.next:  mov     al,[si+E_TYPE]
        or      al,al
        LJZ      .skip
        xor     dx,dx
        cmp     al,T_GOOMBA
        je      .goomba
        cmp     al,T_KOOPA
        je      .koopa
        cmp     al,T_SHELL
        je      .shell
        mov     bx,SPR_MUSHROOM
        jmp     .draw
.goomba:mov     bx,SPR_GOOMBA_FLAT
        cmp     byte [si+E_STATE],ST_FLAT
        je      .draw
        mov     bx,SPR_GOOMBA_WALK
        mov     ax,[tick_count]
        shr     ax,3
        and     ax,1
        mov     dx,ax
        jmp     .draw
.koopa: mov     bx,SPR_KOOPA
        mov     dl,[si+E_DIR]
        jmp     .draw
.shell: mov     bx,SPR_SHELL
.draw:  lea     ax,[si+E_X]
        push    ax
        call    GetFix
        push    ax
        lea     ax,[si+E_Y]
        push    ax
        call    GetFix
        push    ax
        push    bx
        push    dx
        call    DrawWorldSprite
.skip:  add     si,E_SIZE
        dec     cx
        jz      .done
        jmp     near .next
.done:  popa
        ret

; Draw Mario with pose, form, direction, and blink
DrawHero:
        pusha
        cmp     word [hero_invuln],0
        je      .show
        test    word [hero_invuln],2      ; Blink Mario while invulnerable
        LJNZ     .done
.show:  xor     bx,bx
        cmp     byte [hero_ground],0
        jne     .grounded
        mov     bx,2
        jmp     .pose
.grounded:
        cmp     word [hero_vx],0
        je      .pose
        mov     ax,[tick_count]
        shr     ax,2
        and     ax,1
        mov     bx,ax
.pose:  shl     bx,1
        xor     dx,dx
        mov     si,hero_spr_small
        cmp     byte [hero_form],0
        je      .tab
        mov     si,hero_spr_super
        mov     dx,DS_TALL
.tab:   mov     di,[si+bx]
        cmp     byte [hero_face],0
        je      .facing
        or      dx,DS_MIRROR
.facing:push    hero_x
        call    GetFix
        sub     ax,[camera_x]
        push    ax
        push    hero_y
        call    GetFix
        push    ax
        push    di
        push    dx
        call    DrawSprite
.done:  popa
        ret

; Draw full frame to buffer and copy to screen
GameDraw:
        call    ClearFrame
        call    DrawNightSky
        push    word [camera_x]
        call    DrawMap
        call    DrawCastle
        call    DrawEntities
        call    DrawHero
        call    DrawHUD
        call    CopyFrame
        ret
%macro  SPR 4
        push    %1
        push    %2
        push    %3
        push    %4
        call    DrawSprite
%endmacro
%macro  PANEL 6
        push    %1
        push    %2
        push    %3
        push    %4
        push    %5
        push    %6
        call    DrawPanel
%endmacro
%macro  BIGTEXT 5
        push    %1
        push    %2
        push    %3
        push    %4
        push    %5
        call    DrawBigText
%endmacro
%macro  BIGNUM 7
        push    %1
        push    %2
        push    %3
        push    %4
        push    %5
        push    %6
        push    %7
        call    DrawBigNumber
%endmacro

; =====================================================================
; SECTION: Game States, Menus, and Screens
; =====================================================================
DrawPanel:
        push    bp
        mov     bp,sp
        push    ax
        push    word [bp+14]
        push    word [bp+12]
        push    word [bp+10]
        push    word [bp+8]
        push    word [bp+6]
        call    FillRect
        mov     ax,[bp+14]
        add     ax,3
        push    ax
        mov     ax,[bp+12]
        add     ax,3
        push    ax
        mov     ax,[bp+10]
        sub     ax,6
        push    ax
        mov     ax,[bp+8]
        sub     ax,6
        push    ax
        push    COL_TEXT
        call    FillRect
        mov     ax,[bp+14]
        add     ax,4
        push    ax
        mov     ax,[bp+12]
        add     ax,4
        push    ax
        mov     ax,[bp+10]
        sub     ax,8
        push    ax
        mov     ax,[bp+8]
        sub     ax,8
        push    ax
        push    word [bp+4]
        call    FillRect
        pop     ax
        pop     bp
        ret     12

DrawBigChar:
        push    bp
        mov     bp,sp
        pusha
        sub     sp,2
        cld
        mov     al,[bp+8]
        xor     bx,bx
.find:  cmp     al,[font_chars+bx]
        je      .found
        inc     bx
        cmp     bx,FONT_COUNT
        jb      .find
        xor     bx,bx
.found: shl     bx,3
        lea     si,[font_data+bx]
        mov     di,[bp+10]
        mov     cx,8
.row:   lodsb
        mov     dl,al
        mov     ax,[bp+12]
        mov     [bp-18],ax
        mov     bx,8
.col:   test    dl,80h
        jz      .dark
        push    word [bp-18]
        push    di
        push    word [bp+4]
        push    word [bp+4]
        push    word [bp+6]
        call    FillRect
.dark:  mov     ax,[bp+4]
        add     [bp-18],ax
        shl     dl,1
        dec     bx
        jnz     .col
        add     di,[bp+4]
        loop    .row
        add     sp,2
        popa
        pop     bp
        ret     10

DrawBigText:
        push    bp
        mov     bp,sp
        pusha
        mov     si,[bp+8]
        mov     bx,[bp+12]
        mov     cx,[bp+4]
        shl     cx,3
.ch:    mov     al,[si]
        or      al,al
        jz      .done
        xor     ah,ah
        push    bx
        push    word [bp+10]
        push    ax
        push    word [bp+6]
        push    word [bp+4]
        call    DrawBigChar
        add     bx,cx
        inc     si
        jmp     .ch
.done:  popa
        pop     bp
        ret     10

DrawBigNumber:
        push    bp
        mov     bp,sp
        pusha
        mov     cx,[bp+8]
        mov     bx,10
.div:   xor     dx,dx
        mov     ax,[bp+10]
        div     bx
        mov     [bp+10],ax
        mov     ax,[bp+12]
        div     bx
        mov     [bp+12],ax
        push    dx
        loop    .div
        mov     cx,[bp+8]
        mov     si,[bp+16]
        mov     di,[bp+4]
        shl     di,3
.draw:  pop     ax
        add     al,'0'
        xor     ah,ah
        push    si
        push    word [bp+14]
        push    ax
        push    word [bp+6]
        push    word [bp+4]
        call    DrawBigChar
        add     si,di
        loop    .draw
        popa
        pop     bp
        ret     14

DrawTitleScene:
        pusha
        call    ClearFrame
        call    DrawNightSky
        xor     si,si
.ground:push    si
        push    GROUND_Y
        push    TILE_GROUND
        call    DrawTile
        push    si
        push    GROUND_Y+TILE_SIZE
        push    TILE_GROUND
        call    DrawTile
        add     si,TILE_SIZE
        cmp     si,SCREEN_W
        jb      .ground
        ; Decorative background bushes/hills resting on grass
        FILL    86,GROUND_Y-12,24,12,COL_GRASS
        FILL    90,GROUND_Y-16,16,4,COL_GRASS
        FILL    92,GROUND_Y-14,6,3,COL_PIPE_HI
        FILL    74,GROUND_Y-8,48,8,COL_GRASS
        FILL    122,GROUND_Y-6,12,6,COL_GRASS
        FILL    218,GROUND_Y-10,20,10,COL_GRASS
        FILL    222,GROUND_Y-13,12,3,COL_GRASS
        FILL    223,GROUND_Y-11,5,2,COL_PIPE_HI
        mov     si,deco_tab
        mov     cx,DECO_COUNT
.deco:  push    word [si]
        push    word [si+2]
        push    word [si+4]
        call    DrawTile
        add     si,6
        loop    .deco
        SPR     40,GROUND_Y-16,SPR_MARIO_STAND,0
        SPR     170,GROUND_Y-16,SPR_GOOMBA_WALK,0
        SPR     200,GROUND_Y-16,SPR_KOOPA,DS_MIRROR
        SPR     290,GROUND_Y-16,SPR_MUSHROOM,0
        popa
        ret

DrawTitle:
        pusha
        call    DrawTitleScene
        ; Crisp arcade top status bar
        FILL    0,0,SCREEN_W,12,COL_BLACK
        FILL    0,12,SCREEN_W,1,COL_MORTAR
        mov     ax,t_snd_on
        cmp     byte [sound_on],0
        jne     .snd
        mov     ax,t_snd_off
.snd:   push    6
        push    2
        push    ax
        push    COL_TEXT
        call    DrawText
        TEXT    112,2,t_hiscore,COL_TEXT
        NUMBER  180,2,word [hi_score],word [hi_score+2],6,COL_COIN
        mov     ax,t_thm_day
        cmp     byte [night_mode],0
        je      .thm
        mov     ax,t_thm_night
.thm:   push    256
        push    2
        push    ax
        push    COL_COIN
        call    DrawText
        ; Hero Title Plaque with retro corner rivets
        PANEL   16,18,288,64,COL_QBLOCK,COL_HUD
        FILL    22,24,3,3,COL_COIN
        FILL    295,24,3,3,COL_COIN
        FILL    22,73,3,3,COL_COIN
        FILL    295,73,3,3,COL_COIN
        BIGTEXT 30,30,t_title,COL_BLACK,3
        BIGTEXT 28,28,t_title,COL_HERO,3
        TEXT    76,62,t_sub,COL_TEXT
        ; Centered Menu Box with animated cursor
        PANEL   92,88,136,56,COL_QBLOCK,COL_HUD
        mov     ax,COL_COIN
        mov     bx,COL_TEXT
        cmp     byte [menu_sel],0
        je      .colours
        xchg    ax,bx
.colours:
        push    132
        push    98
        push    t_start
        push    ax
        call    DrawText
        push    132
        push    114
        push    t_exit
        push    bx
        call    DrawText
        mov     ax,98
        cmp     byte [menu_sel],0
        je      .cursor
        mov     ax,114
.cursor:mov     dx,114
        test    word [tick_count],16      ; Gentle animated cursor pulse
        jz      .cur_ok
        add     dx,2
.cur_ok:push    dx
        push    ax
        push    '>'
        push    COL_COIN
        call    DrawChar
        TEXT    108,130,t_keys,COL_MORTAR
        popa
        ret

DrawPauseOverlay:
        pusha
        PANEL   80,72,160,56,COL_QBLOCK,COL_HUD
        BIGTEXT 112,80,t_paused,COL_TEXT,2
        TEXT    116,104,t_resume,COL_COIN
        TEXT    108,114,t_totitle,COL_TEXT
        popa
        ret

DrawDyingScene:
        pusha
        call    ClearFrame
        call    DrawNightSky
        push    word [camera_x]
        call    DrawMap
        call    DrawCastle
        call    DrawEntities
        mov     si,SPR_MARIO_JUMP
        xor     dx,dx
        cmp     byte [hero_form],0
        je      .small
        mov     si,SPR_SUPER_JUMP
        mov     dx,DS_TALL
.small: cmp     byte [hero_face],0
        je      .facing
        or      dx,DS_MIRROR
.facing:push    hero_x
        call    GetFix
        sub     ax,[camera_x]
        push    ax
        push    die_y
        call    GetFix
        push    ax
        push    si
        push    dx
        call    DrawSprite
        call    DrawHUD
        popa
        ret

DrawLifeLost:
        pusha
        FILL    0,0,SCREEN_W,SCREEN_H,COL_BLACK
        PANEL   40,36,240,128,COL_QBLOCK,COL_HUD
        BIGTEXT 88,52,t_world,COL_TEXT,2
        SPR     112,92,SPR_MARIO_STAND,0
        BIGTEXT 140,92,t_x,COL_COIN,2
        BIGNUM  156,92,word [lives],0,2,COL_COIN,2
        TEXT    116,132,t_ready,COL_TEXT
        popa
        ret

DrawLevelDone:
        pusha
        FILL    0,0,SCREEN_W,SCREEN_H,COL_BLACK
        PANEL   24,20,272,160,COL_COIN,COL_HUD
        BIGTEXT 48,32,t_complete,COL_COIN,2
        cmp     byte [new_hi],0
        je      .old
        TEXT    100,56,t_newhi,COL_COIN
        jmp     .hi_done
.old:   TEXT    64,56,t_hiscore,COL_TEXT
        NUMBER  176,56,word [hi_score],word [hi_score+2],6,COL_COIN
.hi_done:
        TEXT    64,76,t_score,COL_TEXT
        NUMBER  176,76,word [score],word [score+2],6,COL_COIN
        TEXT    64,92,t_coins,COL_TEXT
        TEXT    176,92,hud_x,COL_COIN
        NUMBER  184,92,word [coins],0,2,COL_COIN
        TEXT    64,108,t_timeleft,COL_TEXT
        NUMBER  176,108,word [done_time],0,3,COL_COIN
        TEXT    64,124,t_bonus,COL_TEXT
        NUMBER  176,124,word [bonus_pts],0,5,COL_COIN
        TEXT    64,140,t_bonusrule,COL_MORTAR
        TEXT    88,160,t_enter,COL_TEXT
        popa
        ret

DrawGameOver:
        pusha
        FILL    0,0,SCREEN_W,SCREEN_H,COL_BLACK
        PANEL   24,36,272,128,COL_HERO,COL_BLACK
        BIGTEXT 52,52,t_gameover,COL_HERO,3
        cmp     byte [new_hi],0
        je      .old
        TEXT    100,84,t_newhi,COL_COIN
        jmp     .hi_done
.old:   TEXT    96,84,t_hiscore,COL_TEXT
        NUMBER  168,84,word [hi_score],word [hi_score+2],6,COL_COIN
.hi_done:
        BIGTEXT 72,100,t_final,COL_TEXT,2
        BIGNUM  112,122,word [score],word [score+2],6,COL_COIN,2
        TEXT    116,148,t_enter,COL_TEXT
        popa
        ret

; Switch game state and run its entry action
ChangeState:
        push    bp
        mov     bp,sp
        push    ax
        push    bx
        mov     ax,[bp+4]
        mov     [state],al
        mov     word [state_timer],0
        call    ClearPresses
        mov     bx,ax
        shl     bx,1
        call    word [enter_table+bx]     ; Jump table: state entry action
        pop     bx
        pop     ax
        pop     bp
        ret     2

; Run one frame of current state via jump table
StateStep:
        push    bx
        mov     bl,[state]
        xor     bh,bh
        shl     bx,1
        call    word [state_table+bx]     ; Jump table: current state frame
        pop     bx
        ret

En_Nothing:
        ret

En_Title:
        mov     byte [menu_sel],0
        call    CheckHighScore
        ret

En_Paused:
        push    SND_PAUSE
        call    PlaySound
        call    DrawPauseOverlay
        call    CopyFrame
        ret

; Start death hop (no hop if pit death)
En_Dying:
        push    ax
        push    SND_DEATH
        call    PlaySound
        mov     ax,[hero_y]
        mov     [die_y],ax
        mov     ax,[hero_y+2]
        mov     [die_y+2],ax
        mov     word [die_vy],DEATH_V0    ; Death animation upward hop
        cmp     byte [hero_dead],2
        jne     .hop
        mov     ax,[hero_vy]
        cmp     ax,0
        jge     .set
        xor     ax,ax
.set:   mov     [die_vy],ax
.hop:   mov     ax,[die_vy]
        mov     [die_vy_old],ax
        mov     word [hero_invuln],0
        pop     ax
        ret

; Snap Mario to flag pole to slide down
En_WinSeq:
        push    SND_FLAG
        call    PlaySound
        push    hero_x
        push    POLE_HERO_X
        call    SetFix
        mov     word [hero_vx],0
        mov     word [hero_vy],0
        mov     byte [hero_ground],1
        mov     word [hero_invuln],0
        mov     byte [win_phase],0
        ret

; Add time_left * 50 bonus and save high score
En_LevelDone:
        push    ax
        push    bx
        push    dx
        mov     ax,[time_left]
        mov     [done_time],ax
        mov     bx,BONUS_PER_SEC
        mul     bx                        ; Time bonus = seconds left * 50
        mov     [bonus_pts],ax
        push    ax
        call    AddScore
        call    CheckHighScore
        push    SND_FANFARE
        call    PlaySound
        pop     dx
        pop     bx
        pop     ax
        ret

En_GameOver:
        call    CheckHighScore
        push    SND_GAMEOVER
        call    PlaySound
        ret

; Title menu: Up/Down, Enter to start, Esc to exit
St_Title:
        pusha
        push    SC_UP
        call    WasPressed
        or      ax,ax
        jnz     .toggle
        push    SC_DOWN
        call    WasPressed
        or      ax,ax
        jz      .keys
.toggle:xor     byte [menu_sel],1
        push    SND_MENU
        call    PlaySound
.keys:  push    SC_ESC
        call    WasPressed
        or      ax,ax
        jnz     .exit
        push    SC_ENTER
        call    WasPressed
        or      ax,ax
        jz      .draw
        cmp     byte [menu_sel],0
        jne     .exit
        call    NewGame
        push    SND_START
        call    PlaySound
        push    GS_PLAYING
        call    ChangeState
        jmp     .done
.exit:  push    GS_EXIT
        call    ChangeState
        jmp     .done
.draw:  call    DrawTitle
        call    CopyFrame
.done:  popa
        ret

; Gameplay state: P pauses, Esc goes to Title
St_Playing:
        pusha
        push    SC_ESC
        call    WasPressed
        or      ax,ax
        jz      .not_esc
        push    GS_TITLE
        call    ChangeState
        jmp     .done
.not_esc:
        push    SC_P
        call    WasPressed
        or      ax,ax
        jz      .run
        push    GS_PAUSED
        call    ChangeState
        jmp     .done
.run:   call    GetTicks
        mov     cx,ax
.step:  call    GameLogic
        cmp     byte [hero_dead],0
        jne     .die
        cmp     byte [hero_won],0
        jne     .win
        loop    .step
        call    GameDraw
        jmp     .done
.die:   push    GS_DYING
        call    ChangeState
        jmp     .done
.win:   push    GS_WINSEQ
        call    ChangeState
.done:  popa
        ret

; Paused state: clock frozen, P resumes
St_Paused:
        pusha
        push    0
        call    ClockUpdate
        push    SC_P
        call    WasPressed
        or      ax,ax
        jz      .not_p
        push    SND_PAUSE
        call    PlaySound
        push    GS_PLAYING
        call    ChangeState
        jmp     .done
.not_p: push    SC_ESC
        call    WasPressed
        or      ax,ax
        jz      .done
        push    GS_TITLE
        call    ChangeState
.done:  popa
        ret

; Death animation, then Life-Lost or Game Over
St_Dying:
        pusha
        push    0
        call    ClockUpdate
        call    GetTicks
        mov     cx,ax
.phys:  mov     ax,[die_vy]
        mov     [die_vy_old],ax
        add     ax,DEATH_GRAVITY
        cmp     ax,DEATH_MAX_FALL
        jle     .g_ok
        mov     ax,DEATH_MAX_FALL
.g_ok:  mov     [die_vy],ax
        add     ax,[die_vy_old]
        sar     ax,1
        push    die_y
        push    ax
        call    AddFix
        inc     word [state_timer]
        loop    .phys
        call    DrawDyingScene
        call    CopyFrame
        cmp     word [state_timer],DYING_TICKS
        jb      .done
        push    die_y
        call    GetFix
        cmp     ax,SCREEN_H
        jl      .done
        dec     word [lives]
        jnz     .lost
        push    GS_GAMEOVER
        call    ChangeState
        jmp     .done
.lost:  push    GS_LIFELOST
        call    ChangeState
.done:  popa
        ret

St_LifeLost:
        pusha
        call    DrawLifeLost
        call    CopyFrame
        call    GetTicks
        add     [state_timer],ax
        cmp     word [state_timer],LIFELOST_TICKS
        jb      .done
        call    ResetLevel
        push    GS_PLAYING
        call    ChangeState
.done:  popa
        ret

; Flag pole slide, walk into castle, wait 1s, then Level Complete
St_WinSeq:
        pusha
        push    0
        call    ClockUpdate
        cmp     byte [win_phase],0
        LJE     .do_slide
        cmp     byte [win_phase],1
        LJE     .do_walk
        ; Phase 2: Mario is inside castle, wait before Level Complete
        call    GetTicks
        add     [state_timer],ax
        cmp     word [state_timer],WIN_WAIT
        LJB     .draw
        push    GS_LEVELDONE
        call    ChangeState
        jmp     near .done
.do_slide:
        call    GetTicks
        mov     cx,ax
.slide: push    hero_y
        push    WIN_SLIDE<<8
        call    AddFix
        loop    .slide
        push    hero_y
        call    GetFix
        mov     bx,ax
        call    HeroHeight
        mov     cx,FLAG_BASE_Y
        sub     cx,ax
        cmp     bx,cx
        LJL     .draw
        ; Reached bottom of pole -> drop onto ground and walk to castle
        push    hero_x
        push    POLE_HERO_X+10
        call    SetFix
        call    HeroHeight
        mov     cx,GROUND_Y
        sub     cx,ax
        push    hero_y
        push    cx
        call    SetFix
        mov     byte [hero_face],0
        mov     byte [hero_ground],1
        mov     word [hero_vx],WIN_WALK_SPD
        mov     byte [win_phase],1
        jmp     near .draw
.do_walk:
        call    GetTicks
        mov     cx,ax
.walk:  push    hero_x
        push    WIN_WALK_SPD
        call    AddFix
        loop    .walk
        push    hero_x
        call    GetFix
        cmp     ax,CASTLE_DOOR_X
        LJL     .draw
        ; Reached castle door -> enter castle and disappear
        mov     word [hero_vx],0
        mov     byte [win_phase],2
        mov     word [state_timer],0
.draw:  call    ClearFrame
        call    DrawNightSky
        push    word [camera_x]
        call    DrawMap
        call    DrawCastle
        call    DrawEntities
        cmp     byte [win_phase],2
        je      .no_hero
        call    DrawHero
.no_hero:
        call    DrawHUD
        call    CopyFrame
.done:  popa
        ret

St_LevelDone:
        pusha
        call    DrawLevelDone
        call    CopyFrame
        push    SC_ENTER
        call    WasPressed
        or      ax,ax
        jz      .done
        push    GS_TITLE
        call    ChangeState
.done:  popa
        ret

St_GameOver:
        pusha
        call    DrawGameOver
        call    CopyFrame
        push    SC_ENTER
        call    WasPressed
        or      ax,ax
        jz      .done
        push    GS_TITLE
        call    ChangeState
.done:  popa
        ret

; =====================================================================
; SECTION: PC Speaker Sound Effects (Bonus)
; =====================================================================
; Turn off PC speaker
SpeakerOff:
        push    ax
        in      al,61h
        and     al,0FCh                   ; Port 61h bits 0-1 = 0 (speaker off)
        out     61h,al
        pop     ax
        ret

; Play next frequency note on PIT Channel 2
SoundNext:
        push    ax
        push    bx
        mov     bx,[snd_ptr]
        mov     ax,[bx+2]
        mov     [snd_timer],ax
        mov     ax,[bx]
        add     word [snd_ptr],4
        or      ax,ax
        jz      .stop
        cmp     ax,SND_REST
        je      .rest
        push    ax
        mov     al,0B6h                   ; PIT channel 2 (speaker), mode 3
        out     43h,al
        pop     ax
        out     42h,al                    ; Send note frequency to PIT port 42h
        mov     al,ah
        out     42h,al
        in      al,61h
        or      al,3                      ; Port 61h bits 0-1 = 1 (speaker on)
        out     61h,al
        jmp     .out
.rest:  call    SpeakerOff
        jmp     .out
.stop:  call    SpeakerOff
        mov     word [snd_ptr],0
        mov     word [snd_prio],0
.out:   pop     bx
        pop     ax
        ret

; Start sound if not muted and higher priority
PlaySound:
        push    bp
        mov     bp,sp
        push    ax
        push    bx
        cmp     byte [sound_on],0
        je      .out
        mov     bx,[bp+4]
        shl     bx,1
        mov     bx,[snd_table+bx]
        mov     ax,[bx]
        cmp     word [snd_ptr],0
        je      .start
        cmp     ax,[snd_prio]
        jb      .out
.start: mov     [snd_prio],ax
        add     bx,2
        mov     [snd_ptr],bx
        call    SoundNext
.out:   pop     bx
        pop     ax
        pop     bp
        ret     2

; Step through sound notes on 30 Hz timer
SoundUpdate:
        push    ax
        cmp     word [snd_ptr],0
        je      .out
        mov     ax,[frame_ticks]
        cmp     ax,[snd_timer]
        jb      .wait
        call    SoundNext
        jmp     .out
.wait:  sub     [snd_timer],ax
.out:   pop     ax
        ret

; M key toggles sound ON/OFF
CheckMute:
        push    ax
        push    SC_M
        call    WasPressed
        or      ax,ax
        jz      .out
        xor     byte [sound_on],1
        jnz     .on
        call    SpeakerOff
        mov     word [snd_ptr],0
        mov     word [snd_prio],0
        jmp     .out
.on:    push    SND_MENU
        call    PlaySound
.out:   pop     ax
        ret

; T key toggles Day / Night theme palette and starry sky
CheckTheme:
        push    ax
        push    SC_T
        call    WasPressed
        or      ax,ax
        jz      .out
        xor     byte [night_mode],1
        call    ApplyThemePalette
        push    SND_MENU
        call    PlaySound
.out:   pop     ax
        ret

; =====================================================================
; SECTION: High Score File I/O (Bonus)
; =====================================================================
; Read saved high score from HISCORE.DAT
LoadHighScore:
        pusha
        mov     word [hi_score],0
        mov     word [hi_score+2],0
        mov     dx,hi_file
        mov     ax,3D00h                  ; INT 21h AH=3Dh: open file to read
        int     21h
        jc      .out
        mov     si,ax
        mov     bx,si
        mov     dx,hi_score
        mov     cx,6
        mov     ah,3Fh                    ; INT 21h AH=3Fh: read 6 bytes
        int     21h
        jnc     .read_ok
        xor     ax,ax
.read_ok:
        mov     di,ax
        mov     bx,si
        mov     ah,3Eh                    ; INT 21h AH=3Eh: close file
        int     21h
        cmp     di,6
        jne     .bad
        mov     ax,[hi_score]
        xor     ax,[hi_score+2]
        xor     ax,CHECK_KEY              ; Verify XOR checksum
        cmp     ax,[hi_check]
        je      .out
.bad:   mov     word [hi_score],0
        mov     word [hi_score+2],0
.out:   popa
        ret

; Save high score and checksum to HISCORE.DAT
SaveHighScore:
        pusha
        mov     ax,[hi_score]
        xor     ax,[hi_score+2]
        xor     ax,CHECK_KEY
        mov     [hi_check],ax
        mov     dx,hi_file
        xor     cx,cx
        mov     ah,3Ch                    ; INT 21h AH=3Ch: create/overwrite file
        int     21h
        jc      .out
        mov     si,ax
        mov     bx,si
        mov     dx,hi_score
        mov     cx,6
        mov     ah,40h                    ; INT 21h AH=40h: write 6 bytes
        int     21h
        mov     bx,si
        mov     ah,3Eh
        int     21h
.out:   popa
        ret

; Save new high score if current score is higher
CheckHighScore:
        push    ax
        mov     ax,[score+2]
        cmp     ax,[hi_score+2]
        ja      .new
        jb      .out
        mov     ax,[score]
        cmp     ax,[hi_score]
        jbe     .out
.new:   mov     ax,[score]
        mov     [hi_score],ax
        mov     ax,[score+2]
        mov     [hi_score+2],ax
        mov     byte [new_hi],1
        call    SaveHighScore
.out:   pop     ax
        ret
INTRO_DURATION  equ     450               ; 15 sec * 30 ticks/sec = 450 ticks
INTRO_LINE_CNT  equ     6

; =====================================================================
; SECTION: 15-Second Typewriter Intro Screen
; =====================================================================
; Show 15s typewriter welcome screen (Enter skips)
ShowIntroScreen:
        pusha
        mov     word [intro_ticks],0
        call    ClearPresses
.loop:  call    WaitTick
        call    SoundUpdate
        call    CheckMute
        call    CheckTheme
        call    GetTicks
        add     [intro_ticks],ax
        cmp     word [intro_ticks],INTRO_DURATION
        LJAE    .done
        push    SC_ENTER
        call    WasPressed
        or      ax,ax
        LJNZ    .done
        push    SC_SPACE
        call    WasPressed
        or      ax,ax
        LJNZ    .done
        push    SC_ESC
        call    WasPressed
        or      ax,ax
        LJNZ    .done
        call    DrawTitleScene
        PANEL   16,8,288,132,COL_COIN,COL_HUD
        mov     cx,[intro_ticks]
        shr     cx,1                      ; Typewriter speed: 1 letter per 2 ticks
        or      cx,cx
        jz      .hint
        mov     bp,intro_lines
        mov     dx,INTRO_LINE_CNT
.line:  push    dx
        mov     bx,[bp+0]
        mov     dx,[bp+2]
        mov     di,[bp+4]
        mov     si,[bp+6]
.char:  or      cx,cx
        jz      .line_end
        mov     al,[si]
        or      al,al
        jz      .line_end
        xor     ah,ah
        push    bx
        push    dx
        push    ax
        push    di
        call    DrawChar
        add     bx,8
        inc     si
        dec     cx
        jmp     .char
.line_end:
        pop     dx
        or      cx,cx
        jz      .hint
        add     bp,8
        dec     dx
        jnz     .line
.hint:  TEXT    84,124,str_intro_skip,COL_MORTAR
        call    CopyFrame
        jmp     .loop
.done:  call    ClearPresses
        popa
        ret
intro_ticks     dw      0

intro_lines:
        dw      72,  20, COL_COIN,    str_intro_1
        dw      108, 44, COL_PIPE_HI, str_intro_2
        dw      104, 58, COL_TEXT,    str_intro_3
        dw      80,  72, COL_TEXT,    str_intro_4
        dw      100, 94, COL_PIPE_HI, str_intro_5
        dw      116, 108,COL_COIN,    str_intro_6
str_intro_1     db      "WELCOME TO SUPER MARIO",0
str_intro_2     db      "TEAM MEMBERS:",0
str_intro_3     db      "SAHRISH BATOOL",0
str_intro_4     db      "MUHAMMAD MOAZ SHAFIE",0
str_intro_5     db      "LAB INSTRUCTOR:",0
str_intro_6     db      "HASSAN SAMI",0
str_intro_skip  db      "PRESS ENTER TO SKIP",0

; =====================================================================
; SECTION: Main Loop, Clean Exit, and Game Data
; =====================================================================
; Main setup and game loop
main:
        call    AllocFrameBuffer
        jnc     .memory_ok
        mov     dx,msg_nomem
        mov     ah,09h
        int     21h
        mov     ax,4C01h
        int     21h
.memory_ok:
        call    SetVideoMode13
        call    SetPalette
        call    ApplyThemePalette
        call    BuildLevel
        call    BuildSprites
        call    InstallHandlers
        mov     ax,[fb_seg]
        mov     [draw_seg],ax
        call    BuildTileCache
        call    LoadHighScore
        call    NewGame
        call    ShowIntroScreen
        push    GS_TITLE
        call    ChangeState
.loop:  call    WaitTick
        call    SoundUpdate
        call    CheckMute
        call    CheckTheme
        call    StateStep
        cmp     byte [state],GS_EXIT
        jne     .loop

; Clean exit: stop sound, restore ISRs, text mode
quit:
        call    SpeakerOff
        call    RestoreHandlers
        call    SetTextMode
        mov     ax,4C00h                  ; INT 21h AH=4Ch: clean exit to DOS
        int     21h
draw_seg        dw      VGA_SEG
fb_seg          dw      0
hud_seg         dw      0
hud_key         dw      0FFFFh,0FFFFh,0FFFFh,0FFFFh,0FFFFh,0FFFFh
palette_tab     db      COL_SKIN,63,45,30
                db      COL_OUTLINE,5,5,8
night_mode      db      0
theme_day_tab   db      COL_SKY,    21,21,63
                db      COL_GRASS,   0,42, 0
                db      COL_PIPE_HI,21,63,21
                db      COL_GROUND, 42,21, 0
                db      COL_BRICK,  42, 0, 0
theme_night_tab db      COL_SKY,     3, 5,16
                db      COL_GRASS,   0,22,14
                db      COL_PIPE_HI, 8,38,28
                db      COL_GROUND, 20,14,18
                db      COL_BRICK,  24, 8,12
star_tab        dw       14,24,  48,38,  82,22, 118,46
                dw      152,28, 188,36, 224,24, 248,50
                dw       30,68,  72,58, 104,76, 140,62
                dw      176,74, 212,56, 296,64, 308,34
cloud_tab       dw       24,34, 118,26, 204,44, 304,30
old_kbd         dd      0
old_tmr         dd      0
handlers_on     db      0
kbd_e0          db      0
tick_count      dw      0
frame_tick      dw      0
frame_ticks     dw      1
chain_acc       dw      0
key_state       times 128 db 0
key_press       times 128 db 0
time_left       dw      LEVEL_TIME
clock_sub       dw      0
clock_last      dw      0
camera_x        dw      0
tile_chars      db      ".GBQMEabcdSoF"
draw_table      dw      DT_sky,      DT_ground,   DT_brick,  DT_question
                dw      DT_question, DT_empty,    DT_pipe_tl,DT_pipe_tr
                dw      DT_pipe_bl,  DT_pipe_br,  DT_stair,  DT_coin
                dw      DT_flag
sprite_chars    db      ".rRsbBywkgG"
sprite_cols     db      0,COL_HERO,4,COL_SKIN,COL_GROUND,1
                db      COL_COIN,COL_TEXT,COL_OUTLINE,COL_GRASS,COL_PIPE_HI
state           db      GS_TITLE
state_timer     dw      0
menu_sel        db      0
win_phase       db      0
die_y           dd      0
die_vy          dw      0
die_vy_old      dw      0
done_time       dw      0
bonus_pts       dw      0
state_table     dw      St_Title,St_Playing,St_Paused,St_Dying,St_LifeLost
                dw      St_WinSeq,St_LevelDone,St_GameOver,En_Nothing
enter_table     dw      En_Title,En_Nothing,En_Paused,En_Dying,En_Nothing
                dw      En_WinSeq,En_LevelDone,En_GameOver,En_Nothing
deco_tab        dw      16,112,TILE_BRICK,  32,112,TILE_Q_COIN, 48,112,TILE_BRICK
                dw      240,128,TILE_PIPE_TL, 256,128,TILE_PIPE_TR
                dw      240,144,TILE_PIPE_BL, 256,144,TILE_PIPE_BR
                dw      32,88,TILE_COIN, 280,112,TILE_COIN
t_title         db      "SUPER MARIO",0
t_sub           db      "COAL SEMESTER PROJECT",0
t_start         db      "START",0
t_exit          db      "EXIT",0
t_keys          db      "UP DOWN ENTER",0
t_paused        db      "PAUSED",0
t_resume        db      "P TO RESUME",0
t_totitle       db      "ESC FOR TITLE",0
t_world         db      "WORLD 1-1",0
t_x             db      "x",0
t_ready         db      "GET READY",0
t_complete      db      "LEVEL COMPLETE",0
t_score         db      "SCORE",0
t_coins         db      "COINS",0
t_timeleft      db      "TIME LEFT",0
t_bonus         db      "BONUS",0
t_bonusrule     db      "TIME LEFT x 50 = BONUS",0
t_enter         db      "PRESS ENTER",0
t_gameover      db      "GAME OVER",0
t_final         db      "FINAL SCORE",0
t_hiscore       db      "HI-SCORE",0
t_newhi         db      "NEW HIGH SCORE!",0
t_snd_on        db      "M SOUND ON",0
t_snd_off       db      "M SOUND OFF",0
t_thm_day       db      "T DAY  ",0
t_thm_night     db      "T NIGHT",0
t_by            db      "PREPARED BY:",0
t_name1         db      "MUHAMMAD MOAZ SHAFIE 25F-0029",0
t_name2         db      "SAHRISH BATOOL 25F-0038",0
t_super         db      "SUPERVISOR: HASSAN SAMI",0
msg_nomem       db      "Not enough memory for the frame buffer.",13,10,"$"
snd_ptr         dw      0
snd_timer       dw      0
snd_prio        dw      0
sound_on        db      1
snd_table       dw      snd_jump,snd_coin,snd_stomp,snd_bump,snd_break
                dw      snd_sprout,snd_powerup,snd_kick,snd_hurt,snd_1up
                dw      snd_flag,snd_fanfare,snd_death,snd_gameover
                dw      snd_menu,snd_start,snd_pause

snd_jump:       dw      1
                dw      1193182/300,1,1193182/400,1,1193182/500,1
                dw      1193182/650,1,1193182/800,1,0,0

snd_coin:       dw      2,N_B5,2,N_E6,6,0,0

snd_stomp:      dw      3,1193182/700,1,1193182/450,1,1193182/300,2,0,0

snd_bump:       dw      1,1193182/120,2,0,0

snd_break:      dw      2,1193182/200,1,1193182/150,1,1193182/260,1
                dw      1193182/110,2,0,0

snd_sprout:     dw      3,1193182/400,1,1193182/600,1,1193182/800,1
                dw      1193182/1000,1,1193182/1200,1,0,0

snd_powerup:    dw      4,N_C5,2,N_E5,2,N_G5,2,N_C6,2,N_E6,2,N_G6,4,0,0

snd_kick:       dw      3,1193182/900,1,1193182/500,1,1193182/1200,2,0,0

snd_hurt:       dw      4,1193182/900,2,1193182/700,2,1193182/500,2
                dw      1193182/350,3,0,0

snd_1up:        dw      4,N_E5,2,N_G5,2,N_E6,2,N_C6,2,N_D6,2,N_G6,4,0,0

snd_flag:       dw      5,1193182/1500,2,1193182/1300,2,1193182/1100,2
                dw      1193182/900,2,1193182/750,2,1193182/600,2
                dw      1193182/450,2,1193182/350,2,0,0

snd_fanfare:    dw      5,N_G4,2,N_C5,2,N_E5,2,N_G5,2,N_C6,2,N_E6,2
                dw      N_G6,8,SND_REST,2,N_G5,3,N_C6,12,0,0

snd_death:      dw      6,N_C6,3,N_G5,3,N_E5,3,N_C5,3,N_G4,4
                dw      1193182/100,8,0,0

snd_gameover:   dw      6,N_C5,6,N_G4,6,1193182/330,6,N_A4,6,N_G4,14,0,0

snd_menu:       dw      1,N_G5,2,0,0

snd_start:      dw      2,N_C5,2,N_G5,2,N_C6,4,0,0

snd_pause:      dw      2,N_C6,2,N_G5,3,0,0
hi_score        dd      0
hi_check        dw      0
new_hi          db      0
hi_file         db      "HISCORE.DAT",0
hero_x          dd      0
hero_y          dd      0
hero_vx         dw      0
hero_vy         dw      0
hero_vy_old     dw      0
hero_invuln     dw      0
hero_chain      dw      0
hero_prev_feet  dw      0
hero_face       db      0
hero_ground     db      0
hero_form       db      0
hero_hp         db      1
hero_jprev      db      0
hero_dead       db      0
hero_won        db      0
score           dd      0
coins           dw      0
lives           dw      START_LIVES
solid_tab       db      0,1,1,1,1,1,1,1,1,1,1,0,0
chain_tab       dw      100,200,400,500,800,1000,2000,4000,5000,8000
flag_tab        dw      5000,5000,2000,800,400,400,100
hero_spr_small  dw      SPR_MARIO_STAND,SPR_MARIO_RUN,SPR_MARIO_JUMP
hero_spr_super  dw      SPR_SUPER_STAND,SPR_SUPER_RUN,SPR_SUPER_JUMP
enemy_init      db      T_GOOMBA,ST_WAIT
                dw      192,GROUND_Y-16
                db      1,0
                db      T_KOOPA,ST_WAIT
                dw      272,GROUND_Y-16
                db      1,0
                db      T_GOOMBA,ST_WAIT
                dw      416,GROUND_Y-16
                db      1,0
                db      T_GOOMBA,ST_WAIT
                dw      544,GROUND_Y-16
                db      1,0
                db      T_KOOPA,ST_WAIT
                dw      624,GROUND_Y-16
                db      1,0
                db      T_GOOMBA,ST_WAIT
                dw      752,GROUND_Y-16
                db      1,0
ent_table       times ENT_MAX*E_SIZE db 0
hud_score       db      "SCORE",0
hud_coins       db      "COINS",0
hud_world       db      "WORLD",0
hud_level       db      "1-1",0
hud_time        db      "TIME",0
hud_lives       db      "LIVES",0
hud_x           db      "x",0
font_chars      db      " ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-:x!.#@>?=+"

; 8x8 bitmap font glyphs
font_data:
        db      000h,000h,000h,000h,000h,000h,000h,000h
        db      070h,088h,088h,0F8h,088h,088h,088h,000h
        db      0F0h,088h,088h,0F0h,088h,088h,0F0h,000h
        db      070h,088h,080h,080h,080h,088h,070h,000h
        db      0F0h,088h,088h,088h,088h,088h,0F0h,000h
        db      0F8h,080h,080h,0F0h,080h,080h,0F8h,000h
        db      0F8h,080h,080h,0F0h,080h,080h,080h,000h
        db      070h,088h,080h,0B8h,088h,088h,070h,000h
        db      088h,088h,088h,0F8h,088h,088h,088h,000h
        db      070h,020h,020h,020h,020h,020h,070h,000h
        db      038h,010h,010h,010h,010h,090h,060h,000h
        db      088h,090h,0A0h,0C0h,0A0h,090h,088h,000h
        db      080h,080h,080h,080h,080h,080h,0F8h,000h
        db      088h,0D8h,0A8h,0A8h,088h,088h,088h,000h
        db      088h,0C8h,0A8h,098h,088h,088h,088h,000h
        db      070h,088h,088h,088h,088h,088h,070h,000h
        db      0F0h,088h,088h,0F0h,080h,080h,080h,000h
        db      070h,088h,088h,088h,0A8h,090h,068h,000h
        db      0F0h,088h,088h,0F0h,0A0h,090h,088h,000h
        db      078h,080h,080h,070h,008h,008h,0F0h,000h
        db      0F8h,020h,020h,020h,020h,020h,020h,000h
        db      088h,088h,088h,088h,088h,088h,070h,000h
        db      088h,088h,088h,088h,088h,050h,020h,000h
        db      088h,088h,088h,0A8h,0A8h,0D8h,088h,000h
        db      088h,088h,050h,020h,050h,088h,088h,000h
        db      088h,088h,050h,020h,020h,020h,020h,000h
        db      0F8h,008h,010h,020h,040h,080h,0F8h,000h
        db      070h,088h,098h,0A8h,0C8h,088h,070h,000h
        db      020h,060h,020h,020h,020h,020h,070h,000h
        db      070h,088h,008h,010h,020h,040h,0F8h,000h
        db      070h,088h,008h,030h,008h,088h,070h,000h
        db      010h,030h,050h,090h,0F8h,010h,010h,000h
        db      0F8h,080h,0F0h,008h,008h,088h,070h,000h
        db      070h,080h,080h,0F0h,088h,088h,070h,000h
        db      0F8h,008h,010h,020h,040h,040h,040h,000h
        db      070h,088h,088h,070h,088h,088h,070h,000h
        db      070h,088h,088h,078h,008h,008h,070h,000h
        db      000h,000h,000h,0F8h,000h,000h,000h,000h
        db      000h,020h,020h,000h,020h,020h,000h,000h
        db      000h,000h,088h,050h,020h,050h,088h,000h
        db      020h,020h,020h,020h,020h,000h,020h,000h
        db      000h,000h,000h,000h,000h,060h,060h,000h
        db      050h,0F8h,0F8h,0F8h,070h,020h,000h,000h
        db      050h,0A8h,088h,088h,050h,020h,000h,000h
        db      080h,040h,020h,010h,020h,040h,080h,000h
        db      070h,088h,008h,010h,020h,000h,020h,000h
        db      000h,000h,0F8h,000h,0F8h,000h,000h,000h
        db      000h,020h,020h,0F8h,020h,020h,000h,000h

; 60x12 level layout map
level_text:
        db      "............................................................"
        db      "............................................................"
        db      "........................................................F..."
        db      "........................................................F..."
        db      "..................ooo...................................F..."
        db      "........................................................F..."
        db      ".......QBQBM......BBB............Q..M.......BBBB....S...F..."
        db      "......................ooo.....ab........oo.........SS...F..."
        db      "...ooo........ab..............cd..................SSS...F..."
        db      "..............cd..............cd.................SSSS...S..."
        db      "GGGGGGGGGGGGGGGGGGGGGG...GGGGGGGGGGGGGGG..GGGGGGGGGGGGGGGGGG"
        db      "GGGGGGGGGGGGGGGGGGGGGG...GGGGGGGGGGGGGGG..GGGGGGGGGGGGGGGGGG"

; 16x16 and 16x32 pixel sprite art
sprite_text:
        db      "....rrrrr......."
        db      "...rrrrrrrrr...."
        db      "...bbbssbs......"
        db      "..bsbsssbsss...."
        db      "..bsbbsssbsss..."
        db      "..bbssssbbbb...."
        db      "....sssssss....."
        db      "...rrBrrrr......"
        db      "..rrrBrrBrrr...."
        db      ".rrrrBBBBrrrr..."
        db      ".ssrBwBBwBrss..."
        db      ".sssBBBBBBsss..."
        db      "..sBBBBBBBBs...."
        db      "...BBB..BBB....."
        db      "..bbb....bbb...."
        db      ".bbbb....bbbb..."
        db      "....rrrrr......."
        db      "...rrrrrrrrr...."
        db      "...bbbssbs......"
        db      "..bsbsssbsss...."
        db      "..bsbbsssbsss..."
        db      "..bbssssbbbb...."
        db      "....sssssss....."
        db      "...rrBrrrr......"
        db      "..rrrBrrBrr....."
        db      ".ssrrBBBBrrss..."
        db      ".ss.BwBBwB.ss..."
        db      "....BBBBBBBB...."
        db      "...BBBBBBBBBB..."
        db      "..bbBB....BBbb.."
        db      ".bbb.......bbb.."
        db      "bbb.........bbb."
        db      "....rrrrr......."
        db      "...rrrrrrrrr...."
        db      "...bbbssbs......"
        db      "..bsbsssbsss...."
        db      "..bsbbsssbsss..."
        db      "..bbssssbbbb...."
        db      "....sssssss....."
        db      ".ss.rrBrrrr.ss.."
        db      "ssr.rrBrrBrr.rss"
        db      "sss.rBBBBBBr.sss"
        db      "....BwBBBBwB...."
        db      "...BBBBBBBBBB..."
        db      "..BBBBBBBBBBBB.."
        db      ".bbBBB....BBBbb."
        db      "bbbb........bbbb"
        db      "bbb..........bbb"
        db      ".....bbbbbb....."
        db      "...bbbbbbbbbb..."
        db      "..bbbbbbbbbbbb.."
        db      ".bbbwwbbbbwwbbb."
        db      ".bbwwwwbbwwwwbb."
        db      "bbbwkwwbbwwkwbbb"
        db      "bbbwkwwbbwwkwbbb"
        db      "bbbbwwbbbbwwbbbb"
        db      ".bbbbbbbbbbbbbb."
        db      "..bbbbyyyybbbb.."
        db      "....yyyyyyyy...."
        db      "....yyyyyyyy...."
        db      ".....yyyyyy....."
        db      "..kkkyyyykkk...."
        db      ".kkkkk..kkkkk..."
        db      ".kkkkk..kkkkk..."
        db      "................"
        db      "................"
        db      "................"
        db      "................"
        db      "................"
        db      "................"
        db      "................"
        db      "................"
        db      "................"
        db      "................"
        db      "..bbbbbbbbbbbb.."
        db      ".bbwkbbbbbbkwbb."
        db      "bbbbbbbbbbbbbbbb"
        db      ".yyyyyyyyyyyyyy."
        db      "..kkkk....kkkk.."
        db      ".kkkkk....kkkkk."
        db      ".........GGG...."
        db      "........GGGGG..."
        db      "........GwkGGy.."
        db      "........GGGGGy.."
        db      ".........GGG...."
        db      "...ggggGGgggg..."
        db      "..gggGGGGGgggg.."
        db      "..gGGyGGGGyGgg.."
        db      "..gggGGGGGgggg.."
        db      "..yyggggggggyy.."
        db      "...yyyyyyyyyy..."
        db      "....yyyyyyyy...."
        db      "....yy....yy...."
        db      "...yyy....yyy..."
        db      "..kkkk....kkkk.."
        db      ".kkkkk....kkkkk."
        db      "................"
        db      "................"
        db      "................"
        db      "................"
        db      "......gggg......"
        db      "....gggGGggg...."
        db      "...gggGGGGggg..."
        db      "..ggGGggggGGgg.."
        db      "..gGGGggggGGGg.."
        db      "..ggggGGGGgggg.."
        db      "..yyggggggggyy.."
        db      "...yyyyyyyyyy..."
        db      "....yyyyyyyy...."
        db      "....kkkkkkkk...."
        db      "................"
        db      "................"
        db      ".....rrrrrr....."
        db      "...rrrrrrrrrr..."
        db      "..rrwwwrrrwwwrr."
        db      ".rrrwwwrrrwwwrrr"
        db      ".rrrrwrrrrrwrrrr"
        db      "rrrrrrrrrrrrrrrr"
        db      "rrrrrrrrrrrrrrrr"
        db      ".rrrrrrrrrrrrrr."
        db      "....ssssssss...."
        db      "....skssssks...."
        db      "....skssssks...."
        db      "....ssssssss...."
        db      "...ssssssssss..."
        db      "...ssssssssss..."
        db      "....bbbbbbbb...."
        db      "................"
        db      "................"
        db      "................"
        db      ".....yyyyyy....."
        db      "....yyyyyyyy...."
        db      "...yyyyyyyyyy..."
        db      "...yywyyyyyyy..."
        db      "...yywyyyyyyy..."
        db      "...yywyyyyyyy..."
        db      "...yyyyyyyyyy..."
        db      "...yyyyyyyyyy..."
        db      "...yyyyyyyyyy..."
        db      "...yyyyyyyyyy..."
        db      "....yyyyyyyy...."
        db      ".....yyyyyy....."
        db      "................"
        db      "................"
        db      "....rrrrr......."
        db      "....rrrrr......."
        db      "...rrrrrrrrr...."
        db      "...rrrrrrrrr...."
        db      "...bbbssbs......"
        db      "...bbbssbs......"
        db      "..bsbsssbsss...."
        db      "..bsbsssbsss...."
        db      "..bsbbsssbsss..."
        db      "..bsbbsssbsss..."
        db      "..bbssssbbbb...."
        db      "..bbssssbbbb...."
        db      "....sssssss....."
        db      "....sssssss....."
        db      "...rrBrrrr......"
        db      "...rrBrrrr......"
        db      "..rrrBrrBrrr...."
        db      "..rrrBrrBrrr...."
        db      ".rrrrBBBBrrrr..."
        db      ".rrrrBBBBrrrr..."
        db      ".ssrBwBBwBrss..."
        db      ".ssrBwBBwBrss..."
        db      ".sssBBBBBBsss..."
        db      ".sssBBBBBBsss..."
        db      "..sBBBBBBBBs...."
        db      "..sBBBBBBBBs...."
        db      "...BBB..BBB....."
        db      "...BBB..BBB....."
        db      "..bbb....bbb...."
        db      "..bbb....bbb...."
        db      ".bbbb....bbbb..."
        db      ".bbbb....bbbb..."
        db      "....rrrrr......."
        db      "....rrrrr......."
        db      "...rrrrrrrrr...."
        db      "...rrrrrrrrr...."
        db      "...bbbssbs......"
        db      "...bbbssbs......"
        db      "..bsbsssbsss...."
        db      "..bsbsssbsss...."
        db      "..bsbbsssbsss..."
        db      "..bsbbsssbsss..."
        db      "..bbssssbbbb...."
        db      "..bbssssbbbb...."
        db      "....sssssss....."
        db      "....sssssss....."
        db      "...rrBrrrr......"
        db      "...rrBrrrr......"
        db      "..rrrBrrBrr....."
        db      "..rrrBrrBrr....."
        db      ".ssrrBBBBrrss..."
        db      ".ssrrBBBBrrss..."
        db      ".ss.BwBBwB.ss..."
        db      ".ss.BwBBwB.ss..."
        db      "....BBBBBBBB...."
        db      "....BBBBBBBB...."
        db      "...BBBBBBBBBB..."
        db      "...BBBBBBBBBB..."
        db      "..bbBB....BBbb.."
        db      "..bbBB....BBbb.."
        db      ".bbb.......bbb.."
        db      ".bbb.......bbb.."
        db      "bbb.........bbb."
        db      "bbb.........bbb."
        db      "....rrrrr......."
        db      "....rrrrr......."
        db      "...rrrrrrrrr...."
        db      "...rrrrrrrrr...."
        db      "...bbbssbs......"
        db      "...bbbssbs......"
        db      "..bsbsssbsss...."
        db      "..bsbsssbsss...."
        db      "..bsbbsssbsss..."
        db      "..bsbbsssbsss..."
        db      "..bbssssbbbb...."
        db      "..bbssssbbbb...."
        db      "....sssssss....."
        db      "....sssssss....."
        db      ".ss.rrBrrrr.ss.."
        db      ".ss.rrBrrrr.ss.."
        db      "ssr.rrBrrBrr.rss"
        db      "ssr.rrBrrBrr.rss"
        db      "sss.rBBBBBBr.sss"
        db      "sss.rBBBBBBr.sss"
        db      "....BwBBBBwB...."
        db      "....BwBBBBwB...."
        db      "...BBBBBBBBBB..."
        db      "...BBBBBBBBBB..."
        db      "..BBBBBBBBBBBB.."
        db      "..BBBBBBBBBBBB.."
        db      ".bbBBB....BBBbb."
        db      ".bbBBB....BBBbb."
        db      "bbbb........bbbb"
        db      "bbbb........bbbb"
        db      "bbb..........bbb"
        db      "bbb..........bbb"
level_orig      equ     $                 ; RAM buffers after code (0 bytes in .COM)
level_work      equ     $+MAP_W*MAP_H
sprite_bmp      equ     level_work+MAP_W*MAP_H
tile_bmp        equ     sprite_bmp+SPRITE_BYTES
SPR_MARIO_STAND equ     sprite_bmp
SPR_MARIO_RUN   equ     sprite_bmp+256
SPR_MARIO_JUMP  equ     sprite_bmp+2*256
SPR_GOOMBA_WALK equ     sprite_bmp+3*256
SPR_GOOMBA_FLAT equ     sprite_bmp+4*256
SPR_KOOPA       equ     sprite_bmp+5*256
SPR_SHELL       equ     sprite_bmp+6*256
SPR_MUSHROOM    equ     sprite_bmp+7*256
SPR_COIN        equ     sprite_bmp+8*256
SPR_SUPER_STAND equ     sprite_bmp+9*256
SPR_SUPER_RUN   equ     sprite_bmp+9*256+512
SPR_SUPER_JUMP  equ     sprite_bmp+9*256+1024
