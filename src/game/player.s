


.proc drawPlayers
    pha                    ;push everything on the stack
    txa
    pha
    tya
    pha
    ldy #$00
@iter:
    lda PLAYER1_POSy, y
    sta PPU_SPRRAMIO      ;load y pos
    lda #$02
    sta PPU_SPRRAMIO      ;load sprite
    tya
    lsr a
    sta PPU_SPRRAMIO      ;load collor palette
    iny
    lda PLAYER1_POSy, y
    sta PPU_SPRRAMIO      ;load x pos
    cpy #7
    iny
    bne @iter

    pla                     ;pull everything from the stack
    tay
    pla
    tax
    pla
    rti

.endproc