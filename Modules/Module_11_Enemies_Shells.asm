; Module 11: Enemies (Goomba, Koopa) and Shells AI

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
