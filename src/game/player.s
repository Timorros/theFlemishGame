.segment "CODE"
.proc initiate_players
; de positie relatief tot de nametable, een tile verspringt per 8
P1_POSX = $08
P1_POSY = $0F
P2_POSX = $F0
P2_POSY = $0F
P3_POSX = $08
P3_POSY = $D7
P4_POSX = $F0
P4_POSY = $D7

    lda #P1_POSY
    sta PLAYER_DATA_1
    lda #P1_POSX
    sta PLAYER_DATA_1 + 1
    lda #$00
    sta PLAYER_DATA_1 + 2
    
    lda #P2_POSY
    sta PLAYER_DATA_2
    lda #P2_POSX
    sta PLAYER_DATA_2 + 1
    lda #$00
    sta PLAYER_DATA_2 + 2
    
    lda #P3_POSY
    sta PLAYER_DATA_3
    lda #P3_POSX
    sta PLAYER_DATA_3 + 1
    lda #$00
    sta PLAYER_DATA_3 + 2
    
    lda #P4_POSY
    sta PLAYER_DATA_4
    lda #P4_POSX
    sta PLAYER_DATA_4 + 1
    lda #$00
    sta PLAYER_DATA_4 + 2
    rts
.endproc

.proc drawPlayers
HOOD_SPRITE1 = $D0
HOOD_SPRITE2 = $E0
HOOD_SPRITE3 = $F0
HOOD_SPRITE4 = $D0
FACE_SPRITE = $C0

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
    iny             ;account controller input
    cpy #12
    bne @drawFace

    rts
.endproc

.proc updatePlayers
    walkSpeed = $01

    ldy #$00
    @loop:
    lda PLAYER_DATA_1 + 2, y
    tax
    and #%00000001          ;button A
    beq :+

    :txa
    and #%00000010         ;button B
    beq :+

    :txa
    and #%00000100         ;button SELECT
    beq :+

    :txa
    and #%00001000         ;button START
    beq :+

    :txa
    and #%00010000         ;button UP
    beq :+
    tax
    lda PLAYER_DATA_1, y
    sec
    sbc #walkSpeed
    sta PLAYER_DATA_1, y
    txa

    :txa
    and #%00100000         ;button DOWN
    beq :+
    tax
    lda #walkSpeed
    clc
    adc PLAYER_DATA_1, y
    sta PLAYER_DATA_1, y
    txa

    :txa
    and #%01000000         ;button LEFT
    beq :+
    tax
    lda PLAYER_DATA_1 + 1, y
    sec
    sbc #walkSpeed
    sta PLAYER_DATA_1 + 1, y
    txa

    :txa
    and #%10000000         ;button RIGHT
    beq :+
    tax
    lda #walkSpeed
    clc
    adc PLAYER_DATA_1 + 1, y
    sta PLAYER_DATA_1 + 1, y
    txa

    :iny
    iny
    iny
    cpy #12
    bne @loop

    rts
.endproc