.segment "BSS"

timer_framesPassed: .res 1 ; als dit 50 is, is er 1 seconde gepasseerd
timer_currentMinutes: .res 1
timer_currentSeconds: .res 1
timer_flags: .res 1 ; XXXX XXRD
; R = is timer running?
; D = is timer done?


.segment "CODE"
timer_frameRate = 50 ; const framerate van de nmi routine, eigenlijk 50.007Hz ma kwni 0.42Hz ernaast boeit nie echt denkik 

SR_InitTimer:
    lda #0
    sta timer_framesPassed

    ; timer start bij 60 seconden
    lda #2
    sta timer_currentSeconds
    lda #0
    sta timer_currentMinutes

    lda #%00000000
    sta timer_flags

    RTS

.proc SR_UpdateTimer

    ; Kijk als timer is running.
    ; zo confusing sobsobsobsobs
    lda #%00000010
    bit timer_flags
    beq endUpdate ; branch on Z = 1

    ; inc timer_framesPassed met 1
    inc timer_framesPassed
    lda timer_framesPassed
    cmp #timer_frameRate ; als timer_framesPassed = timer_frameRate
    bne endUpdate
    ; timer_framesPassed is 50

    ; reset timer_framesPassed
    lda #0
    sta timer_framesPassed


    ; Kijk als het naar de volgende minuut moet gaan
    lda timer_currentSeconds
    cmp #0
    beq nextMinute

    dec timer_currentSeconds ; Als seconds niet 0 is, gwn decrementen
    jmp endUpdate

    nextMinute:
    lda timer_currentMinutes
    cmp #0 ; Timer is klaar als het 0 is
    bne decMinute
    jsr SR_SetTimerDone
    ; TIJDELIJK: HAAL WEG BIJ KEY MECHANIC!!!
    ;jsr SR_InitTimer
    ;jsr SR_StartTimer
    jmp endUpdate

    decMinute:
    dec timer_currentMinutes
    lda #59
    sta timer_currentSeconds

    endUpdate:
    RTS
.endproc

SR_CheckIfTimerDone:
    lda #%00000001
    bit timer_flags
    beq @endSR
    jsr SR_OnTimerZeroEvent
    @endSR:
    RTS

SR_OnTimerZeroEvent:
    jsr SR_RevealRandomDoor ; Reveal random door
    ; Start the timer opnieuw
    jsr SR_InitTimer
    jsr SR_StartTimer
    RTS

SR_StartTimer:
    lda #%00000010 ; set Running bit of timer_flags
    ora timer_flags
    sta timer_flags
    RTS

SR_SetTimerDone: 
    lda #%00000001 ; running false en done true
    sta timer_flags
    RTS

SR_DrawTimer: ; wordt gecalled in nmi-vblank!
    lda game_state
    cmp #STATE_PLAYING
    bne ReturnFromTimer

    numberZero = $30
    divider = $3A

    lda #$20
    sta PPU_ADDR
    lda #($20 + 14)
    sta PPU_ADDR

    ; hzooo
    LDA #$00
    STA PPU_SCROLL
    STA PPU_SCROLL

    ; Write tile $31
    ; snap nieee
    lda timer_currentMinutes
    clc 
    adc #numberZero

    sta PPU_VRAM_IO

    lda #divider
    sta PPU_VRAM_IO

    ; Start voor seconden

    JSR SR_GetOffsets

    txa
    clc
    adc #numberZero
    sta PPU_VRAM_IO

    tya
    clc
    adc #numberZero
    sta PPU_VRAM_IO
ReturnFromTimer:
    RTS


; offset in XY registers
SR_GetOffsets:
    ldx #0
    lda timer_currentSeconds

    GetTientalOffset:
    cmp #10
    BCC GetEenheidOffset

    SEC
    SBC #10
    inx
    
    JMP GetTientalOffset
    GetEenheidOffset:
    ; gwn A naar Y register
    tay
    RTS