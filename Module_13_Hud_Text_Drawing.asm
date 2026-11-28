; Module 13: HUD, Bitmap Font, and Drawing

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
        push    word [camera_x]
        call    DrawMap
        call    DrawEntities
        call    DrawHero
        call    DrawHUD
        call    CopyFrame
        ret
