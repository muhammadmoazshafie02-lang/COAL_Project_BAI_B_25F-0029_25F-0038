; Module 12: Level Reset and Frame Game Rules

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
