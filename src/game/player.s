


.proc drawPlayers
    pha                    ;push everything on the stack
    txa
    pha
    tya
    pha

    lda #$01                ;push sprite indexes in reverse order on stack to be used later
    pha
    lda #$01        ;p3
    pha
    lda #$01        ;p2
    pha
    lda #$01        ;p1
    pha

    ldy #$00
@iter:
    lda PLAYER_DATA_1, y
    sta PPU_SPRRAM_IO      ;load y pos
    pla
    sta PPU_SPRRAM_IO      ;load sprite
    tya
    lsr a
    sta PPU_SPRRAM_IO      ;load collor palette
    iny
    lda PLAYER_DATA_1, y
    sta PPU_SPRRAM_IO      ;load x pos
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