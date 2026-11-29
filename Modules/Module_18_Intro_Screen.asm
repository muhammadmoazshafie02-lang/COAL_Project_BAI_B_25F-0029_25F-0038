; Module 18: 15-Second Typewriter Intro Screen

INTRO_DURATION  equ     450               ; 15 sec * 30 ticks/sec = 450 ticks
INTRO_LINE_CNT  equ     6

; Show 15s typewriter welcome screen (Enter skips)
ShowIntroScreen:
        pusha
        mov     word [intro_ticks],0
        call    ClearPresses
.loop:  call    WaitTick
        call    SoundUpdate
        call    CheckMute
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
