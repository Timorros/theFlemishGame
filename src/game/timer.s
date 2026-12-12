.segment "BSS"
timer_framesPassed: .res 1 ; Houdt de gepasseerde frames bij: als dit 50 is, is er 1 seconde gepasseerd en wordt het gereset naar 0.
timer_currentMinutes: .res 1 ; Houdt de huidige minuten bij.
timer_currentSeconds: .res 1 ; Houdt de huidige seconden bij.
timer_flags: .res 1 ; XXXX XXRD
; R = is timer running? 1 = ja
; D = is timer done? 1 = ja


.segment "CODE"
timer_frameRate = 50 ; const framerate van de nmi routine afgerond (50.007Hz)

; Stelt de seconden en minuten in, reset timer_framesPassed en reset timer_flags
SR_InitTimer: 
    lda #0 ; Timer frames passed is 0 in het begin
    sta timer_framesPassed ; Timer frames passed is 0 in het begin 

    ; Timer start bij 60 seconden
    lda #2 ; Start seconden, is 0 dus lda #0 moet niet opnieuw
    sta timer_currentSeconds ; Start seconden
    lda #0 ; Start minuten.
    sta timer_currentMinutes ; Start minuten.

    lda #%00000000 ; Reset timer flags, timer is nog niet aan het runnen en is nog niet done.
    sta timer_flags ; Sla de nieuwe flags op in timer_flags

    RTS ; Einde SR_InitTimer

; Update de timer
.proc SR_UpdateTimer

    ; ------------- Kijk als timer aan het runnen is. -------------
    lda #%00000010 ; Selecteer de running flag.
    bit timer_flags ; AND met timer_flags
    beq endUpdate ; branch on Z = 1, dus als de flag 0 is

    
    inc timer_framesPassed ; Er is een frame gepasseerd dus increase dat met 1.
    lda timer_framesPassed ; Laad het aantal gepasseerde frames in A.
    cmp #timer_frameRate ; Vergelijk het met de frameRate.
    bne endUpdate ; Branch naar endUpdate als er nog geen 50 frames zijn gepasseerd.

    ; ------------- Branch skipped: Timer_framesPassed is 50. -------------

    lda #0 ; Laad 0 in A voor timer_framesPassed.
    sta timer_framesPassed ; Reset timer_framesPassed naar 0.

    ; ------------- Kijk als het naar de volgende minuut moet gaan -------------
    lda timer_currentSeconds ; Haalt currentSeconds op.
    cmp #0 ; Kijk als het al 0 is.
    beq nextMinute ; Ga naar nextMinute als het 0 is.

    ; ------------- Branch skipped: Decrement seconden en eindig de subroutine -------------
    dec timer_currentSeconds ; Decrement currentSeconds
    jmp endUpdate ; Eindig de subroutine

    ; ------------- Branch taken: Checkt het aantal minuten en branch op basis daarvan -------------
    nextMinute:
    lda timer_currentMinutes ; Haalt currentMinutes op.
    cmp #0 ; Kijk als het al 0 is, als het 0 is, is de timer klaar.
    bne decMinute ; Ga naar decMinute als het nog niet 0 is.
    ; ------------- Branch skipped: Roep SR_SetTimerDone op en eindig de subroutine -------------
    jsr SR_SetTimerDone
    jmp endUpdate
    ; ------------- Branch taken: Decrement minuten en eindig de subroutine -------------
    decMinute:
    dec timer_currentMinutes ; Decrement currentMinutes
    lda #59 ; Zet seconden op 59 seconden.
    sta timer_currentSeconds ; Zet seconden op 59 seconden.

    endUpdate:
    RTS
.endproc

; Roep SR_OnTimerZeroEvent op als bit 0 van timer_flags 1, anders doet het niks.
SR_CheckIfTimerDone:

    lda #%00000001 ; Test bit 0 van timer_flags.
    bit timer_flags ; Test bit 0 van timer_flags.
    beq @endSR ; Ga naar endSR als bit 0 = 0
    jsr SR_OnTimerZeroEvent ; Ga naar SR_OnTimerZeroEvent als bit 0 = 1
    @endSR:
    RTS

; Wordt opgeroepen als de timer klaar is, wordt gechecked in SR_CheckIfTimerDone.
SR_OnTimerZeroEvent:
    jsr SR_RevealRandomDoor ; Reveal een willekeurige deur.
    
    jsr SR_InitTimer ; Initialiseer de timer opnieuw.
    jsr SR_StartTimer ; Start de timer opnieuw.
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