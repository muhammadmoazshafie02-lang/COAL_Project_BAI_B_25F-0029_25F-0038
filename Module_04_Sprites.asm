; Module 4: Custom Palette and Sprites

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
