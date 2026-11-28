timer_frameRate = $1000 ; const framerate van de nmi routine
timer_framesPassed = $1001 ; als dit 50 is, is er 1 seconde gepasseerd
timer_currentTime = $1002 
timer_flags = $1003 ; XXXX XXRD
; R = is timer running?
; D = is timer done?



SR_InitTimer:
    lda #50 ; eigenlijk 50.007Hz ma kwni 0.42Hz ernaast boeit nie echt denkik 
    sta timer_frameRate

    lda #0
    sta timer_framesPassed

    lda #60 ; timer start bij 60 seconden
    sta timer_currentTime

    lda #%00000010
    sta timer_flags

    RTS

.proc SR_UpdateTimer:

    ; Kijk als timer is running.
    ; zo confusing sobsobsobsobs
    lda #%00000010
    bit timer_flags
    beq endUpdate ; branch on Z = 1

    ; inc timer_framesPassed met 1
    inc timer_framesPassed

    lda timer_framesPassed
    cmp #50 ; als timer_framesPassed = 50
    bne endUpdate:
    ; timer_framesPassed is 50

    ; reset timer_framesPassed
    lda #0
    sta timer_framesPassed

    dec timer_currentTime ; decreases timer_currentTime met 1
    
    lda timer_currentTime
    cmp #0
    bne endUpdate ; timer_currentTime is nog niet 0

    ; timer_currentTime is 0
    lda #%00000001 ; timer moet stoppen met runnen en timer is done
    sta timer_flags

    endUpdate:
    RTS
.endproc

SR_StartTimer:
    lda #%00000010 ; set Running bit of timer_flags
    ora timer_flags
    sta timer_flags
    RTS