; Module 16: High Score File I/O (Bonus)

; Read saved high score from HISCORE.DAT
LoadHighScore:
        pusha
        mov     word [hi_score],0
        mov     word [hi_score+2],0
        mov     dx,hi_file
        mov     ax,3D00h                  ; INT 21h AH=3Dh: open file to read
        int     21h
        jc      .out
        mov     si,ax
        mov     bx,si
        mov     dx,hi_score
        mov     cx,6
        mov     ah,3Fh                    ; INT 21h AH=3Fh: read 6 bytes
        int     21h
        jnc     .read_ok
        xor     ax,ax
.read_ok:
        mov     di,ax
        mov     bx,si
        mov     ah,3Eh                    ; INT 21h AH=3Eh: close file
        int     21h
        cmp     di,6
        jne     .bad
        mov     ax,[hi_score]
        xor     ax,[hi_score+2]
        xor     ax,CHECK_KEY              ; Verify XOR checksum
        cmp     ax,[hi_check]
        je      .out
.bad:   mov     word [hi_score],0
        mov     word [hi_score+2],0
.out:   popa
        ret

; Save high score and checksum to HISCORE.DAT
SaveHighScore:
        pusha
        mov     ax,[hi_score]
        xor     ax,[hi_score+2]
        xor     ax,CHECK_KEY
        mov     [hi_check],ax
        mov     dx,hi_file
        xor     cx,cx
        mov     ah,3Ch                    ; INT 21h AH=3Ch: create/overwrite file
        int     21h
        jc      .out
        mov     si,ax
        mov     bx,si
        mov     dx,hi_score
        mov     cx,6
        mov     ah,40h                    ; INT 21h AH=40h: write 6 bytes
        int     21h
        mov     bx,si
        mov     ah,3Eh
        int     21h
.out:   popa
        ret

; Save new high score if current score is higher
CheckHighScore:
        push    ax
        mov     ax,[score+2]
        cmp     ax,[hi_score+2]
        ja      .new
        jb      .out
        mov     ax,[score]
        cmp     ax,[hi_score]
        jbe     .out
.new:   mov     ax,[score]
        mov     [hi_score],ax
        mov     ax,[score+2]
        mov     [hi_score+2],ax
        mov     byte [new_hi],1
        call    SaveHighScore
.out:   pop     ax
        ret
