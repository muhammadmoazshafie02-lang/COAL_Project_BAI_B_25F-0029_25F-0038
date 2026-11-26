; Module 2: VGA Video Mode, Pixels, and Rectangles

; Switch to VGA 320x200 256-color mode
SetVideoMode13:
        push    ax
        mov     ax,0013h                  ; INT 10h AH=00h: VGA 320x200 256-color
        int     10h
        pop     ax
        ret

; Return to normal DOS 80x25 text mode
SetTextMode:
        push    ax
        mov     ax,0003h                  ; INT 10h AH=00h: 80x25 text mode
        int     10h
        pop     ax
        ret

; Draw one pixel at (x, y) if inside screen
PutPixel:
        push    bp
        mov     bp,sp
        push    ax
        push    bx
        push    di
        push    es
        mov     ax,[bp+8]
        mov     bx,[bp+6]
        cmp     ax,SCREEN_W
        jae     .skip
        cmp     bx,SCREEN_H
        jae     .skip
        mov     di,bx
        shl     di,8
        shl     bx,6
        add     di,bx                     ; y*256 + y*64 = y*320 (faster than MUL)
        add     di,ax
        mov     es,[draw_seg]
        mov     al,[bp+4]
        mov     [es:di],al
.skip:  pop     es
        pop     di
        pop     bx
        pop     ax
        pop     bp
        ret     6

; Draw filled rectangle with screen edge clipping
FillRect:
        push    bp
        mov     bp,sp
        pusha
        push    es
        mov     es,[draw_seg]
        mov     ax,[bp+12]
        mov     bx,[bp+10]
        mov     cx,[bp+8]
        mov     dx,[bp+6]
        cmp     ax,0
        jge     .left_ok
        add     cx,ax
        xor     ax,ax
.left_ok:
        cmp     bx,0
        jge     .top_ok
        add     dx,bx
        xor     bx,bx
.top_ok:
        mov     si,SCREEN_W
        sub     si,ax
        cmp     cx,si
        jle     .right_ok
        mov     cx,si
.right_ok:
        mov     si,SCREEN_H
        sub     si,bx
        cmp     dx,si
        jle     .bottom_ok
        mov     dx,si
.bottom_ok:
        cmp     cx,0
        jle     .done
        cmp     dx,0
        jle     .done
        mov     di,bx
        shl     di,8
        shl     bx,6
        add     di,bx
        add     di,ax
        mov     al,[bp+4]
        mov     bx,dx
        cld
.row:   push    di
        push    cx
        rep     stosb                     ; Fast row fill using string instruction
        pop     cx
        pop     di
        add     di,SCREEN_W
        dec     bx
        jnz     .row
.done:  pop     es
        popa
        pop     bp
        ret     10
