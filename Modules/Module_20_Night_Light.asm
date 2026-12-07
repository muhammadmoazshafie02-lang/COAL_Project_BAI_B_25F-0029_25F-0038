; night.asm - Day / Night Theme Toggle, VGA Palette Swap, and Sky Scenery

SC_T            equ     14h               ; T key: toggle Day/Night theme
THEME_PAL_COUNT equ     5
STAR_COUNT      equ     16
CLOUD_COUNT     equ     4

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

; Draw bright sun and parallax clouds when Day Mode is active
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

; T key toggles Day / Night theme palette and sky scenery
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

; Theme data & sky coordinates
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
t_thm_day       db      "T DAY  ",0
t_thm_night     db      "T NIGHT",0
