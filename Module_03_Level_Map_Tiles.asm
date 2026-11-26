; Module 3: Level Map and Tile Drawing

; Convert text map into numeric tile codes
BuildLevel:
        pusha
        mov     si,level_text
        mov     di,level_orig
        mov     cx,MAP_W*MAP_H
.next:  mov     al,[si]
        inc     si
        xor     bx,bx
.find:  cmp     al,[tile_chars+bx]
        je      .found
        inc     bx
        cmp     bx,TILE_KINDS
        jb      .find
        xor     bx,bx
.found: mov     [di],bl
        inc     di
        loop    .next
        popa
        ret

; Restore working map from original map
ResetMap:
        push    cx
        push    si
        push    di
        push    es
        push    ds
        pop     es
        mov     si,level_orig
        mov     di,level_work
        mov     cx,(MAP_W*MAP_H)/2
        cld
        rep     movsw                     ; Fast 16-bit copy: restore working map
        pop     es
        pop     di
        pop     si
        pop     cx
        ret

; Get tile code at world pixel (px, py)
GetTile:
        push    bp
        mov     bp,sp
        push    bx
        push    dx
        mov     bx,[bp+6]
        mov     ax,[bp+4]
        cmp     bx,0
        jl      .solid
        cmp     bx,WORLD_W
        jge     .solid
        cmp     ax,0
        jl      .sky
        cmp     ax,MAP_H*TILE_SIZE
        jge     .sky
        shr     ax,4
        mov     dx,ax
        shl     ax,6
        shl     dx,2
        sub     ax,dx                     ; row*64 - row*4 = row*60 (map width=60)
        shr     bx,4
        add     bx,ax
        mov     al,[level_work+bx]
        xor     ah,ah
        jmp     .out
.solid: mov     ax,TILE_GROUND
        jmp     .out
.sky:   xor     ax,ax
.out:   pop     dx
        pop     bx
        pop     bp
        ret     4

; Draw one 16x16 tile using jump table
DrawTile:
        push    bp
        mov     bp,sp
        pusha
        mov     si,[bp+8]
        mov     di,[bp+6]
        mov     bx,[bp+4]
        cmp     bx,TILE_KINDS
        jb      .known
        xor     bx,bx
.known: shl     bx,1
        jmp     word [draw_table+bx]      ; Jump table indexed by tile code

DT_sky:
        TRECT   0,0,16,16,COL_SKY
        jmp     DT_done

DT_ground:
        TRECT   0,0,16,16,COL_GROUND
        TRECT   0,15,16,1,COL_BLACK
        TRECT   15,0,1,16,COL_BLACK
        cmp     di,GROUND_Y
        LJNE     DT_done
        TRECT   0,0,16,3,COL_GRASS
        jmp     DT_done

DT_brick:
        TRECT   0,0,16,16,COL_BRICK
        TRECT   0,5,16,1,COL_MORTAR
        TRECT   0,10,16,1,COL_MORTAR
        TRECT   0,15,16,1,COL_MORTAR
        TRECT   7,0,1,5,COL_MORTAR
        TRECT   3,6,1,4,COL_MORTAR
        TRECT   11,6,1,4,COL_MORTAR
        TRECT   7,11,1,4,COL_MORTAR
        jmp     DT_done

DT_question:
        TRECT   0,0,16,16,COL_QBLOCK
        TRECT   0,0,16,1,COL_QMARK
        TRECT   0,15,16,1,COL_QMARK
        TRECT   0,0,1,16,COL_QMARK
        TRECT   15,0,1,16,COL_QMARK
        TRECT   5,3,6,2,COL_QMARK
        TRECT   9,5,2,3,COL_QMARK
        TRECT   6,7,4,2,COL_QMARK
        TRECT   6,9,2,2,COL_QMARK
        TRECT   6,12,2,2,COL_QMARK
        jmp     DT_done

DT_empty:
        TRECT   0,0,16,16,COL_EMPTY
        TRECT   0,0,16,1,COL_BLACK
        TRECT   0,15,16,1,COL_BLACK
        TRECT   0,0,1,16,COL_BLACK
        TRECT   15,0,1,16,COL_BLACK
        jmp     DT_done

DT_pipe_tl:
        TRECT   0,0,16,16,COL_PIPE
        TRECT   3,1,3,14,COL_PIPE_HI
        TRECT   0,0,16,1,COL_BLACK
        TRECT   0,15,16,1,COL_BLACK
        TRECT   0,0,1,16,COL_BLACK
        jmp     DT_done

DT_pipe_tr:
        TRECT   0,0,16,16,COL_PIPE
        TRECT   0,0,16,1,COL_BLACK
        TRECT   0,15,16,1,COL_BLACK
        TRECT   15,0,1,16,COL_BLACK
        jmp     DT_done

DT_pipe_bl:
        TRECT   0,0,16,16,COL_SKY
        TRECT   2,0,14,16,COL_PIPE
        TRECT   5,0,3,16,COL_PIPE_HI
        TRECT   2,0,1,16,COL_BLACK
        jmp     DT_done

DT_pipe_br:
        TRECT   0,0,16,16,COL_SKY
        TRECT   0,0,14,16,COL_PIPE
        TRECT   13,0,1,16,COL_BLACK
        jmp     DT_done

DT_stair:
        TRECT   0,0,16,16,COL_STAIR
        TRECT   0,0,16,1,COL_TEXT
        TRECT   0,0,1,16,COL_TEXT
        TRECT   0,15,16,1,COL_EMPTY
        TRECT   15,0,1,16,COL_EMPTY
        jmp     DT_done

DT_coin:
        TRECT   0,0,16,16,COL_SKY
        TRECT   5,2,6,12,COL_COIN
        TRECT   4,4,8,8,COL_COIN
        TRECT   7,4,2,8,COL_QMARK
        jmp     DT_done

DT_flag:
        TRECT   0,0,16,16,COL_SKY
        TRECT   7,0,2,16,COL_TEXT

DT_done:
        popa
        pop     bp
        ret     6

; Draw visible map columns using camera_x
DrawMap:
        push    bp
        mov     bp,sp
        pusha
        mov     ax,[bp+4]
        mov     bx,ax
        shr     bx,4
        and     ax,15                     ; camera_x mod 16 for 1-pixel scrolling
        neg     ax
        push    ax
        xor     si,si
.column:mov     ax,bx
        add     ax,si
        cmp     ax,MAP_W
        LJAE     .done
        mov     di,ax
        mov     ax,si
        shl     ax,4
        add     ax,[bp-18]
        mov     dx,ax
        xor     cx,cx
.row:   cmp     byte [level_work+di],TILE_SKY
        je      .next
        push    dx
        mov     ax,cx
        shl     ax,4
        push    ax
        mov     al,[level_work+di]
        xor     ah,ah
        cmp     al,TILE_GROUND
        jne     .picture
        cmp     cx,GROUND_ROW
        jne     .picture
        mov     al,TILE_GRASS_VARIANT
.picture:
        shl     ax,8
        add     ax,tile_bmp
        push    ax
        call    BlitTile
.next:  add     di,MAP_W
        inc     cx
        cmp     cx,MAP_H
        jb      .row
        inc     si
        cmp     si,VIS_COLS+1
        LJB      .column
.done:  pop     ax
        popa
        pop     bp
        ret     2

GrabTile:
        push    bp
        mov     bp,sp
        pusha
        push    ds
        push    es
        mov     si,[bp+6]
        mov     di,[bp+4]
        push    cs
        pop     es
        mov     ax,[draw_seg]
        mov     ds,ax
        mov     cx,TILE_SIZE
        cld
.row:   push    cx
        mov     cx,TILE_SIZE/2
        rep     movsw
        pop     cx
        add     si,SCREEN_W-TILE_SIZE
        loop    .row
        pop     es
        pop     ds
        popa
        pop     bp
        ret     4

; Pre-draw all tiles once into cache for speed
BuildTileCache:
        pusha
        xor     si,si
.tile:  push    0
        push    0
        push    si
        call    DrawTile
        mov     ax,si
        shl     ax,8
        add     ax,tile_bmp
        push    0
        push    ax
        call    GrabTile
        inc     si
        cmp     si,TILE_KINDS
        jb      .tile
        push    0
        push    GROUND_Y
        push    TILE_GROUND
        call    DrawTile
        push    GROUND_Y*SCREEN_W
        push    tile_bmp+TILE_GRASS_VARIANT*256
        call    GrabTile
        popa
        ret

; Copy one cached 16x16 tile to frame buffer
BlitTile:
        push    bp
        mov     bp,sp
        pusha
        push    es
        mov     es,[draw_seg]
        mov     ax,[bp+8]
        mov     si,[bp+4]
        mov     cx,TILE_SIZE
        cmp     ax,0
        jge     .left_ok
        add     cx,ax
        sub     si,ax
        xor     ax,ax
.left_ok:
        mov     dx,SCREEN_W
        sub     dx,ax
        cmp     cx,dx
        jle     .right_ok
        mov     cx,dx
.right_ok:
        cmp     cx,0
        jle     .done
        mov     di,[bp+6]
        mov     bx,di
        shl     di,8
        shl     bx,6
        add     di,bx
        add     di,ax
        cld
        mov     dx,TILE_SIZE
        cmp     cx,TILE_SIZE
        jne     .clipped
.fast:  movsw
        movsw
        movsw
        movsw
        movsw
        movsw
        movsw
        movsw
        add     di,SCREEN_W-TILE_SIZE
        dec     dx
        jnz     .fast
        jmp     .done
.clipped:
        mov     bx,TILE_SIZE
        sub     bx,cx
.slow:  push    cx
        rep     movsb
        pop     cx
        add     si,bx
        add     di,SCREEN_W
        sub     di,cx
        dec     dx
        jnz     .slow
.done:  pop     es
        popa
        pop     bp
        ret     6
