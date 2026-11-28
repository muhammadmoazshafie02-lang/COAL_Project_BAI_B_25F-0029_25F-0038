; Module 9: Mario Physics and Tile Collision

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
