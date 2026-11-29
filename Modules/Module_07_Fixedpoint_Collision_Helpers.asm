; Module 7: Fixed-Point Math and Collision Helpers

; Save whole pixels into 24.8 fixed-point dword
SetFix:
        push    bp
        mov     bp,sp
        push    ax
        push    dx
        push    bx
        mov     bx,[bp+6]
        mov     ax,[bp+4]
        mov     dx,ax
        shl     ax,8                      ; 24.8 fixed-point: pixels * 256
        sar     dx,8
        mov     [bx],ax
        mov     [bx+2],dx
        pop     bx
        pop     dx
        pop     ax
        pop     bp
        ret     4

; Read whole pixel part from 24.8 dword
GetFix:
        push    bp
        mov     bp,sp
        push    bx
        mov     bx,[bp+4]
        mov     ax,[bx+1]                 ; Middle 16 bits = whole pixels (no jitter)
        pop     bx
        pop     bp
        ret     2

; Add 8.8 signed velocity to 24.8 position
AddFix:
        push    bp
        mov     bp,sp
        push    ax
        push    dx
        push    bx
        mov     bx,[bp+6]
        mov     ax,[bp+4]
        cwd
        add     [bx],ax
        adc     [bx+2],dx                 ; 32-bit add with carry into high word
        pop     bx
        pop     dx
        pop     ax
        pop     bp
        ret     4

; Get map array offset: row * 60 + col
MapIndex:
        push    bp
        mov     bp,sp
        push    dx
        mov     ax,[bp+4]
        mov     dx,ax
        shl     ax,6
        shl     dx,2
        sub     ax,dx
        add     ax,[bp+6]
        pop     dx
        pop     bp
        ret     4

; Return 1 if tile at (px, py) is solid
SolidAt:
        push    bp
        mov     bp,sp
        push    bx
        push    word [bp+6]
        push    word [bp+4]
        call    GetTile
        mov     bx,ax
        mov     al,[solid_tab+bx]
        xor     ah,ah
        pop     bx
        pop     bp
        ret     4

; Check if any solid tile lies on a vertical line
ColumnSolid:
        push    bp
        mov     bp,sp
        push    bx
        push    cx
        mov     bx,[bp+6]
        mov     cx,bx
        add     cx,[bp+4]
        dec     cx
.loop:  cmp     bx,cx
        jle     .probe
        mov     bx,cx
.probe: push    word [bp+8]
        push    bx
        call    SolidAt
        or      ax,ax
        jnz     .out
        cmp     bx,cx
        jge     .out
        add     bx,8
        jmp     .loop
.out:   pop     cx
        pop     bx
        pop     bp
        ret     6

; Return 1 if two boxes overlap (AABB collision)
RectOverlap:
        push    bp
        mov     bp,sp
        mov     ax,[bp+10]
        add     ax,[bp+6]
        cmp     [bp+18],ax
        jge     .no
        mov     ax,[bp+18]
        add     ax,[bp+14]
        cmp     [bp+10],ax
        jge     .no
        mov     ax,[bp+8]
        add     ax,[bp+4]
        cmp     [bp+16],ax
        jge     .no
        mov     ax,[bp+16]
        add     ax,[bp+12]
        cmp     [bp+8],ax
        jge     .no
        mov     ax,1
        jmp     .out
.no:    xor     ax,ax
.out:   pop     bp
        ret     16

; Check if Mario is stomping enemy from above
IsStomp:
        push    bp
        mov     bp,sp
        push    bx
        xor     ax,ax
        cmp     word [bp+4],0
        jle     .out
        mov     bx,[bp+6]
        add     bx,TILE_SIZE/2            ; Stomp if feet were in enemy upper half
        cmp     [bp+8],bx
        jg      .out
        mov     ax,1
.out:   pop     bx
        pop     bp
        ret     6

; Return 16 (Small Mario) or 32 (Super Mario)
HeroHeight:
        mov     ax,TILE_SIZE
        cmp     byte [hero_form],0
        je      .out
        mov     ax,2*TILE_SIZE
.out:   ret
