
.proc initiate_players
P1_POSX = $20
P1_POSY = $20
P2_POSX = $80
P2_POSY = $20
P3_POSX = $20
P3_POSY = $80
P4_POSX = $80
P4_POSY = $80
    ldy #$01

    lda #P1_POSY
    sta PLAYER_DATA_1
    lda #P1_POSX
    sta PLAYER_DATA_1, y
    
    lda #P2_POSY
    sta PLAYER_DATA_2
    lda #P2_POSX
    sta PLAYER_DATA_2, y
    
    lda #P3_POSY
    sta PLAYER_DATA_3
    lda #P3_POSX
    sta PLAYER_DATA_3, y
    
    lda #P4_POSY
    sta PLAYER_DATA_4
    lda #P4_POSX
    sta PLAYER_DATA_4, y
    rts
.endproc

.proc drawPlayers
HOOD_SPRITE1 = $01
HOOD_SPRITE2 = $02
HOOD_SPRITE3 = $03
HOOD_SPRITE4 = $01
FACE_SPRITE = $0c

    lda #HOOD_SPRITE4                ;push sprite indexes in reverse order on stack to be used later
    pha
    lda #HOOD_SPRITE3        ;p3
    pha
    lda #HOOD_SPRITE2        ;p2
    pha
    lda #HOOD_SPRITE1        ;p1
    pha

    ldy #$00
    ldx oamOffset
@iter:
    lda PLAYER_DATA_1, y
    sta oam, x      ;load y pos
    inx
    pla
    sta oam, x      ;load sprite
    inx
    tya
    cmp #$09        ;switch(A == 9)
    bne :+
    lda #$01        ;case true:
    sta oam, x
    jmp :++

    :               ;case false:
    lda #$00
    sta oam, x

    :               ;continue
    inx
    iny
    lda PLAYER_DATA_1, y
    sta oam, x      ;load x pos
    inx
    iny
    iny
    cpy #12
    bne @iter

    ldy #$00
@drawFace:
    lda PLAYER_DATA_1, y
    sta oam, x      ;load y pos
    inx
    lda #FACE_SPRITE
    sta oam, x      ;load sprite
    inx
    lda #$01
    sta oam, x      ;load collor palette
    inx
    iny
    lda PLAYER_DATA_1, y
    sta oam, x      ;load x pos
    inx
    iny
    iny         ;account controller input
    cpy #12
    bne @drawFace

    rts
.endproc