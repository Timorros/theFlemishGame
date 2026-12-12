playerHeight = $40
xOffset = $20
.proc enter_game_won
	txa
	pha

	ldx #0

	lda #$20
	pha
	lda #$40
	pha
	lda #$60
	pha
	lda #$80
	pha
	@loop:

	lda #playerHeight
	sta player_data, x
	pla
	clc
	adc #xOffset
	sta player_data+1, x
	txa
	clc
	adc #$10
	tax
	cpx #$40
	bne @loop

	lda key_state
	sec
	sbc #$01
	lsr
	lsr
	lsr
	lsr
	tax
	lda #playerHeight - 8
	sta player_data, x

	pla
	tax
	rts
.endproc

.proc state_game_won
	jsr drawPlayers
    ldy oamOffset

    lda #playerHeight
    sta oam, y
    iny
    lda #$fe
    sta oam, y
    iny
    lda #$03
    sta oam, y
    iny
    ldx key_state
    lda #xOffset
    clc
    @multiplication:
    adc #$20
    dex
    bne @multiplication
    sta oam, y
    iny

    lda #playerHeight
    sta oam, y
    iny
    lda #$ff
    sta oam, y
    iny
    lda #$03
    sta oam, y
    iny
    ldx key_state
    lda #xOffset
    clc
    @multiplication2:
    adc #$20
    dex
    bne @multiplication2
	adc #$08
    sta oam, y
    iny

	tya
	sta oamOffset
	rts
.endproc