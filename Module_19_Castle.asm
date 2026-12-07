; castle.asm - End-of-Level Castle and Walk-In Win Sequence

CASTLE_X        equ     914               ; End-of-level castle world X
CASTLE_DOOR_X   equ     928               ; X where Mario enters castle door
WIN_WALK_SPD    equ     0100h             ; 1.0 px/tick walk into castle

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

; Run flag-pole slide, walk into castle doorway, and trigger Level Complete
CastleWinStep:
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
