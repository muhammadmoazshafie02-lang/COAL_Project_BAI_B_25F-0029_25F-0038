; Module 10: Blocks, Coins, Power-ups, and Damage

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
        mov     byte [level_work+bx],TILE_SKY  ; Super Mario breaks brick into sky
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
