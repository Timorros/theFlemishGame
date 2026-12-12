playerHeight = $80
xOffset = $20
.proc enter_game_won
	jsr stop_music
	lda #SFX_DOOR
	jsr play_sfx

	txa						;save x register
	pha						;

	ldx #0

	lda #$20				;pushing space from xOffset to player sprite
	pha						;
	lda #$40				;
	pha						;
	lda #$60				;
	pha						;
	lda #$80				;
	pha			

	@loop:
	lda #playerHeight		;ypos is the same for every player
	sta player_data, x		;escept for the winner which will be changed after this
	pla						;load next offset from the stack
	clc						;
	adc #xOffset			;adding offset on the left
	sta player_data+1, x	;setting ypos
	txa						;
	clc						;
	adc #$10				;increase x to get to next player data
	tax						;
	cpx #$40				;
	bne @loop				;loop if last player sprite wasn't reached

	lda key_state			;set the winner 8 pixels higher
	sec						;
	sbc #$01				;
	asl						;
	asl						;
	asl						;
	asl						;
	tax						;
	lda #playerHeight - 8	;
	sta player_data, x		;

	pla
	tax						;restore x register
	rts
.endproc

.proc state_game_won
	lda gamepad_new		;start new game with the press of start
	and #PAD_START		;
	beq :+				;
	lda #STATE_START_MENU
	jmp change_state;

	:
	jsr draw_podium		;draws the sprites
	rts
.endproc

.proc draw_podium
	jsr drawPlayers

    ldy oamOffset

;draw sprite 1 of podium---------------------------------------------------------------------------------------------------
    lda #playerHeight	
    sta oam, y			;write ypos
    iny
    lda #$fe
    sta oam, y			;write sprite nr.
    iny
    lda #$03			;write color palette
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

;draw sprite 2 of podium---------------------------------------------------------------------------------------------------
    lda #playerHeight
    sta oam, y			;same as above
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
	sta oamOffset		;save oam offset just for good measure

	lda #$FF
	@loop:
    sta oam, Y			;hiding all the other sprites
    iny
    iny
    iny
    iny
    bne @loop            ; x wraps from 252 to 0 after 64 sprites


	rts
.endproc