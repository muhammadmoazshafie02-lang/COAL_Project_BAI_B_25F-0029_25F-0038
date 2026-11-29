; Module 15: PC Speaker Sound Effects (Bonus)

; Turn off PC speaker
SpeakerOff:
        push    ax
        in      al,61h
        and     al,0FCh                   ; Port 61h bits 0-1 = 0 (speaker off)
        out     61h,al
        pop     ax
        ret

; Play next frequency note on PIT Channel 2
SoundNext:
        push    ax
        push    bx
        mov     bx,[snd_ptr]
        mov     ax,[bx+2]
        mov     [snd_timer],ax
        mov     ax,[bx]
        add     word [snd_ptr],4
        or      ax,ax
        jz      .stop
        cmp     ax,SND_REST
        je      .rest
        push    ax
        mov     al,0B6h                   ; PIT channel 2 (speaker), mode 3
        out     43h,al
        pop     ax
        out     42h,al                    ; Send note frequency to PIT port 42h
        mov     al,ah
        out     42h,al
        in      al,61h
        or      al,3                      ; Port 61h bits 0-1 = 1 (speaker on)
        out     61h,al
        jmp     .out
.rest:  call    SpeakerOff
        jmp     .out
.stop:  call    SpeakerOff
        mov     word [snd_ptr],0
        mov     word [snd_prio],0
.out:   pop     bx
        pop     ax
        ret

; Start sound if not muted and higher priority
PlaySound:
        push    bp
        mov     bp,sp
        push    ax
        push    bx
        cmp     byte [sound_on],0
        je      .out
        mov     bx,[bp+4]
        shl     bx,1
        mov     bx,[snd_table+bx]
        mov     ax,[bx]
        cmp     word [snd_ptr],0
        je      .start
        cmp     ax,[snd_prio]
        jb      .out
.start: mov     [snd_prio],ax
        add     bx,2
        mov     [snd_ptr],bx
        call    SoundNext
.out:   pop     bx
        pop     ax
        pop     bp
        ret     2

; Step through sound notes on 30 Hz timer
SoundUpdate:
        push    ax
        cmp     word [snd_ptr],0
        je      .out
        mov     ax,[frame_ticks]
        cmp     ax,[snd_timer]
        jb      .wait
        call    SoundNext
        jmp     .out
.wait:  sub     [snd_timer],ax
.out:   pop     ax
        ret

; M key toggles sound ON/OFF
CheckMute:
        push    ax
        push    SC_M
        call    WasPressed
        or      ax,ax
        jz      .out
        xor     byte [sound_on],1
        jnz     .on
        call    SpeakerOff
        mov     word [snd_ptr],0
        mov     word [snd_prio],0
        jmp     .out
.on:    push    SND_MENU
        call    PlaySound
.out:   pop     ax
        ret
