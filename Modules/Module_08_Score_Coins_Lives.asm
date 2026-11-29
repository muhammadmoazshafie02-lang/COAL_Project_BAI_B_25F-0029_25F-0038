; Module 8: Score, Coins, and Lives

; Add points to 32-bit score (max 999,999)
AddScore:
        push    bp
        mov     bp,sp
        push    ax
        mov     ax,[bp+4]
        add     [score],ax
        adc     word [score+2],0          ; 32-bit score carry (up to 999,999)
        cmp     word [score+2],MAX_SCORE>>16
        jb      .ok
        ja      .clamp
        cmp     word [score],MAX_SCORE&0FFFFh
        jbe     .ok
.clamp: mov     word [score],MAX_SCORE&0FFFFh
        mov     word [score+2],MAX_SCORE>>16
.ok:    pop     ax
        pop     bp
        ret     2

; Add 1 life (max 99) and play 1-UP sound
AddLife:
        cmp     word [lives],MAX_LIVES
        jae     .out
        inc     word [lives]
        push    SND_1UP
        call    PlaySound
.out:   ret

; Add 1 coin; 100 coins give 1 extra life
AddCoin:
        push    SND_COIN
        call    PlaySound
        inc     word [coins]
        cmp     word [coins],100          ; 100 coins = reset to 0 + 1 extra life
        jb      .out
        mov     word [coins],0
        call    AddLife
.out:   ret

; Give stomp chain points (100..8000, then 1-UP)
StompScore:
        push    bx
        push    SND_STOMP
        call    PlaySound
        mov     bx,[hero_chain]
        cmp     bx,10
        jae     .oneup
        shl     bx,1
        push    word [chain_tab+bx]
        call    AddScore
        jmp     .count
.oneup: call    AddLife
.count: cmp     word [hero_chain],255
        jae     .out
        inc     word [hero_chain]
.out:   pop     bx
        ret
