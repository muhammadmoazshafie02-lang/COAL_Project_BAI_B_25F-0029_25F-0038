AllocFrameBuffer:
        push    ax
        mov     ax,cs
        add     ax,1000h
        mov     [fb_seg],ax
        add     ax,FB_PARAS
        mov     [hud_seg],ax
        add     ax,HUD_PARAS
        jc      .fail
        cmp     ax,[2]
        ja      .fail
        clc
        jmp     .out
.fail:  stc
.out:   pop     ax
        ret

ClearFrame:
        push    ax
        push    cx
        push    di
        push    es
        mov     es,[draw_seg]
        xor     di,di
        cld
        mov     ax,(COL_SKY<<8)|COL_SKY
        mov     cx,(MAP_H*TILE_SIZE*SCREEN_W)/2
        rep     stosw
        xor     ax,ax
        mov     cx,((SCREEN_H-MAP_H*TILE_SIZE)*SCREEN_W)/2
        rep     stosw
        pop     es
        pop     di
        pop     cx
        pop     ax
        ret

CopyFrame:
        push    ax
        push    cx
        push    si
        push    di
        push    ds
        push    es
        mov     ax,[fb_seg]
        mov     ds,ax
        mov     ax,VGA_SEG
        mov     es,ax
        xor     si,si
        xor     di,di
        mov     cx,(SCREEN_W*SCREEN_H)/2
        cld
        rep     movsw
        pop     es
        pop     ds
        pop     di
        pop     si
        pop     cx
        pop     ax
        ret

UpdateCamera:
        push    bp
        mov     bp,sp
        push    bx
        push    cx
        mov     ax,[bp+4]
        mov     bx,[camera_x]
        mov     cx,ax
        sub     cx,bx
        cmp     cx,CAMERA_FOLLOW_X
        jle     .keep
        mov     cx,ax
        sub     cx,CAMERA_FOLLOW_X
        cmp     cx,MAX_CAMERA
        jle     .limited
        mov     cx,MAX_CAMERA
.limited:
        cmp     cx,bx
        jle     .keep
        mov     bx,cx
.keep:  mov     [camera_x],bx
        cmp     ax,bx
        jge     .left_ok
        mov     ax,bx
.left_ok:
        cmp     ax,WORLD_W-TILE_SIZE
        jle     .right_ok
        mov     ax,WORLD_W-TILE_SIZE
.right_ok:
        pop     cx
        pop     bx
        pop     bp
        ret     2
