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
	; lda gamepad_new		;start new game with the press of start
	; and #PAD_START		;
	; beq :+				;
	; jmp start_new_game	;

	; :
	jsr draw_podium
	rts
.endproc

.proc draw_podium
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

    ldx key_state		;get x pos of winner
    dex
	txa
	asl					;multiplicate by 16(#bits in player struct)
	asl					;
	asl					;
	asl					;
	tax
	inx					;get x component
	lda player_data, X	;
	sec					;
	sbc #$04			;shift half a sprite to the left
	sta oam, y			;store x pos in oam
    iny

;sprite 2 of podium---------------------------------------------------------------------------------------------------
    lda #playerHeight
    sta oam, y
    iny
    lda #$ff
    sta oam, y
    iny
    lda #$03
    sta oam, y
    iny

    ldx key_state		;get x pos of winner
    dex
	txa
	asl					;multiplicate by 16(#bits in player struct)
	asl					;
	asl					;
	asl					;
	tax
	inx					;get x component
	lda player_data, X	;
	clc					;
	adc #$04			;shift half a sprite to the left
	sta oam, y			;store x pos in oam
    iny

	tya
	sta oamOffset

	lda #$FF
	@loop:
    sta oam, y          ; Y byte of each sprite
    iny
    iny
    iny
    iny
    bne @loop            ; x wraps from 252 to 0 after 64 sprites

	rts
.endproc