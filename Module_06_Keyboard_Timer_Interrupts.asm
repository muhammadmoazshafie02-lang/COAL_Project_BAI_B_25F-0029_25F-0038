; Module 6: Keyboard (INT 09h) and Timer (INT 08h) Interrupts

; INT 09h ISR: update held and newly pressed keys
KeyboardHandler:
        push    ax
        push    bx
        push    ds
        push    cs
        pop     ds
        in      al,60h                    ; Read hardware scan code from port 60h
        cmp     al,0E0h                   ; E0h = extended key prefix (arrows)
        jne     .not_e0
        mov     byte [kbd_e0],1
        jmp     .eoi
.not_e0:cmp     al,0E1h
        je      .eoi
        mov     ah,[kbd_e0]
        mov     byte [kbd_e0],0
        mov     bl,al
        and     bl,7Fh
        or      ah,ah
        jz      .real
        cmp     bl,2Ah
        je      .eoi
        cmp     bl,36h
        je      .eoi
.real:  xor     bh,bh
        test    al,80h                    ; Bit 7 = 1 means key released
        jnz     .release
        cmp     byte [key_state+bx],0
        jne     .held
        mov     byte [key_press+bx],1
.held:  mov     byte [key_state+bx],1
        jmp     .eoi
.release:
        mov     byte [key_state+bx],0
.eoi:   mov     al,20h
        out     20h,al                    ; Send EOI to interrupt controller
        pop     ds
        pop     bx
        pop     ax
        iret

; Return 1 in AX if key is currently held
IsKeyDown:
        push    bp
        mov     bp,sp
        push    bx
        mov     bx,[bp+4]
        and     bx,7Fh
        mov     al,[key_state+bx]
        xor     ah,ah
        pop     bx
        pop     bp
        ret     2

; Return 1 in AX if key was just pressed
WasPressed:
        push    bp
        mov     bp,sp
        push    bx
        mov     bx,[bp+4]
        and     bx,7Fh
        xor     al,al
        xchg    al,[key_press+bx]         ; Atomic read+clear (safe from ISR)
        xor     ah,ah
        pop     bx
        pop     bp
        ret     2

ClearPresses:
        push    ax
        push    cx
        push    di
        push    es
        push    ds
        pop     es
        mov     di,key_press
        mov     cx,64
        xor     ax,ax
        cld
        rep     stosw
        pop     es
        pop     di
        pop     cx
        pop     ax
        ret

; INT 08h ISR: 30 Hz game clock, chain to BIOS
TimerHandler:
        push    ax
        push    ds
        push    cs
        pop     ds
        inc     word [tick_count]
        mov     ax,[chain_acc]
        add     ax,PIT_DIVISOR            ; Carry triggers 18.2 Hz BIOS chaining
        mov     [chain_acc],ax
        jc      .chain
        mov     al,20h
        out     20h,al
        pop     ds
        pop     ax
        iret
.chain: pop     ds
        pop     ax
        jmp     far [cs:old_tmr]          ; Chain to original BIOS timer ISR

; Save old INT 08h/09h and install our ISRs
InstallHandlers:
        push    ax
        push    bx
        push    cx
        push    dx
        push    di
        push    es
        push    ds
        pop     es
        mov     di,key_state
        mov     cx,128
        xor     ax,ax
        cld
        rep     stosw
        mov     [tick_count],ax
        mov     [frame_tick],ax
        mov     word [frame_ticks],1
        mov     [chain_acc],ax
        mov     [kbd_e0],al
        mov     ax,3509h                  ; DOS AH=35h: get old INT 09h vector
        int     21h
        mov     [old_kbd],bx
        mov     [old_kbd+2],es
        mov     dx,KeyboardHandler
        mov     ax,2509h                  ; DOS AH=25h: set new INT 09h vector
        int     21h
        mov     ax,3508h
        int     21h
        mov     [old_tmr],bx
        mov     [old_tmr+2],es
        mov     dx,TimerHandler
        mov     ax,2508h
        int     21h
        cli
        mov     al,36h
        out     43h,al                    ; PIT command port 43h (channel 0)
        mov     ax,PIT_DIVISOR
        out     40h,al                    ; Write timer divisor to PIT port 40h
        mov     al,ah
        out     40h,al
        sti
        mov     byte [handlers_on],1
        pop     es
        pop     di
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret

; Restore BIOS timer, keyboard, and buffer on exit
RestoreHandlers:
        cmp     byte [handlers_on],0
        LJE      .done
        push    ax
        push    dx
        push    ds
        push    es
        cli
        mov     al,36h
        out     43h,al
        xor     ax,ax
        out     40h,al
        out     40h,al
        sti
        lds     dx,[cs:old_tmr]
        mov     ax,2508h
        int     21h
        lds     dx,[cs:old_kbd]
        mov     ax,2509h
        int     21h
        push    cs
        pop     ds
        mov     ax,0040h
        mov     es,ax
        mov     ax,[es:001Ah]
        mov     [es:001Ch],ax             ; Clear BIOS key buffer on exit
        and     byte [es:0017h],0F0h
        and     byte [es:0096h],0FCh
        mov     byte [handlers_on],0
        pop     es
        pop     ds
        pop     dx
        pop     ax
.done:  ret

; Wait for next 30 Hz timer tick
WaitTick:
        push    ax
        push    bx
.wait:  mov     ax,[tick_count]
        cmp     ax,[frame_tick]
        je      .wait
        mov     bx,ax
        sub     ax,[frame_tick]
        mov     [frame_ticks],ax
        mov     [frame_tick],bx
        pop     bx
        pop     ax
        ret

; Get elapsed ticks since last frame
GetTicks:
        mov     ax,[frame_ticks]
        cmp     ax,MAX_CATCHUP
        jbe     .low
        mov     ax,MAX_CATCHUP
.low:   or      ax,ax
        jnz     .out
        mov     ax,1
.out:   ret

; Reset level timer to 300 seconds
ClockReset:
        push    ax
        mov     word [time_left],LEVEL_TIME
        mov     word [clock_sub],0
        mov     ax,[tick_count]
        mov     [clock_last],ax
        pop     ax
        ret

; Update 1-second level clock from timer ticks
ClockUpdate:
        push    bp
        mov     bp,sp
        push    bx
        push    dx
        mov     ax,[tick_count]
        mov     bx,ax
        sub     ax,[clock_last]
        mov     [clock_last],bx
        cmp     word [bp+4],0
        je      .out
        add     ax,[clock_sub]
        xor     dx,dx
        mov     bx,TICKS_PER_SEC
        div     bx
        mov     [clock_sub],dx
        cmp     ax,[time_left]
        jb      .take
        mov     word [time_left],0
        jmp     .out
.take:  sub     [time_left],ax
.out:   mov     ax,[time_left]
        pop     dx
        pop     bx
        pop     bp
        ret     2
