; Module 14: Game States, Menus, and Screens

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
        TEXT    120,2,t_hiscore,COL_TEXT
        NUMBER  192,2,word [hi_score],word [hi_score+2],6,COL_COIN
        mov     ax,t_snd_on
        cmp     byte [sound_on],0
        jne     .snd
        mov     ax,t_snd_off
.snd:   push    8
        push    2
        push    ax
        push    COL_TEXT
        call    DrawText
        PANEL   16,12,288,64,COL_QBLOCK,COL_HUD
        BIGTEXT 30,24,t_title,COL_BLACK,3
        BIGTEXT 28,22,t_title,COL_HERO,3
        TEXT    76,56,t_sub,COL_TEXT
        PANEL   96,84,128,56,COL_QBLOCK,COL_HUD
        mov     ax,COL_COIN
        mov     bx,COL_TEXT
        cmp     byte [menu_sel],0
        je      .colours
        xchg    ax,bx
.colours:
        push    124
        push    94
        push    t_start
        push    ax
        call    DrawText
        push    124
        push    110
        push    t_exit
        push    bx
        call    DrawText
        mov     ax,94
        cmp     byte [menu_sel],0
        je      .cursor
        mov     ax,110
.cursor:push    108
        push    ax
        push    '>'
        push    COL_COIN
        call    DrawChar
        TEXT    104,126,t_keys,COL_MORTAR
        PANEL   16,160,288,40,COL_QBLOCK,COL_HUD
        TEXT    112,165,t_by,COL_COIN
        TEXT    44,173,t_name1,COL_TEXT
        TEXT    68,181,t_name2,COL_TEXT
        TEXT    68,189,t_super,COL_MORTAR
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
        push    word [camera_x]
        call    DrawMap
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

; Flag pole slide, wait 1s, then Level Complete
St_WinSeq:
        pusha
        push    0
        call    ClockUpdate
        cmp     byte [win_phase],0
        jne     .vanish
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
        jl      .draw
        push    hero_y
        push    cx
        call    SetFix
        mov     byte [win_phase],1
        mov     word [state_timer],0
        jmp     .draw
.vanish:call    GetTicks
        add     [state_timer],ax
        cmp     word [state_timer],WIN_WAIT
        jb      .draw
        push    GS_LEVELDONE
        call    ChangeState
        jmp     .done
.draw:  call    ClearFrame
        push    word [camera_x]
        call    DrawMap
        call    DrawEntities
        cmp     byte [win_phase],0
        jne     .no_hero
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
