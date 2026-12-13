playerHeight = $80
xOffset = $20

WON_ROW_TITLE=4 
WON_COL_TITLE=10

WON_ROW_PRESS =25 
WON_COL_PRESS= 10

WON_ROW_SCORE = 18      ; score onder de spelers


.segment "RODATA"
txt_win_press: .byte "PRESS START", 0
txt_win_title: .byte "MAZE ESCAPED", 0

.segment "CODE"
.proc enter_game_won
	jsr stop_music
	lda #SFX_DOOR
	jsr play_sfx

	jsr add_win_score
	jsr draw_text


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
	lda #playerHeight		;ypos is the same for every player					;placing the players in line and load idle sprite instead of keeping last showed sprite
	sta player_data, x		;escept for the winner which will be changed after this
	pla						;load next offset from the stack
	clc						;
	adc #xOffset			;adding offset on the left
	sta player_data+1, x	;setting ypos
	lda #$00
	sta player_data + PLAYER_ANIM_FRAME , x

	txa						;
	clc						;
	adc #$10				;increase x to get to next player data
	tax						;
	cpx #$40				;
	bne @loop				;loop if last player sprite wasn't reached

	lda key_state			;set the winner player 8 pixels higher so it stands on the pedestal
	sec						;
	sbc #$01				;
	asl						;
	asl						;
	asl						;
	asl						;
	tax						;
	lda #playerHeight - 8	;
	sta player_data, x		;

	jsr draw_win_scores

	pla
	tax						;restore x register
	rts
.endproc

.proc state_game_won
	lda gamepad_new		;start new game with the press of start
	and #PAD_START		;
	beq :+				;
	lda #STATE_CREDITS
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

.proc draw_text
	DRAW_TEXT NAMETABLE_ADDR(WON_ROW_PRESS, WON_COL_PRESS), txt_win_press
	DRAW_TEXT NAMETABLE_ADDR(WON_ROW_TITLE, WON_COL_TITLE), txt_win_title
	rts
.endproc

; add_win_score: de winnaar krijgt +1 score
.proc add_win_score
    txa                         ; X bewaren
    pha
    ldx key_state               ; 1-4
    dex                         ; => 0-3 (index player_score)
    lda player1_score, x
    cmp #9						; 9 is max
    bcs @done                   
    inc player1_score, x
@done:
    pla
    tax                         ; X terug zetten
    rts
.endproc

; draw_win_scores: tekent de score van elke speler
.proc draw_win_scores
    ldx #0                      ; X = offset in player_data
    ldy #0                      ; Y = 0-3 = index in de scores (player_score)
@loop:
	;address in ppu is 16 bits dus eerst highy byte dan low byte
    lda PPU_STATUS              ; reset de write-latch
    lda #>NAMETABLE_ADDR(WON_ROW_SCORE, 0) ; calculate nametable address en pak highbyte, highbyte hangt enkel van row af, collumn zal deze niet increasen
    sta PPU_ADDR                ; store high byte 
    lda player_data + PLAYER_X, x ; x-pos van de speler nemen
    lsr
    lsr
    lsr                         ; delen door 8 = tilekolom
    clc
    adc #<NAMETABLE_ADDR(WON_ROW_SCORE, 0) ; tileKollom + low byte van begin van rij
    sta PPU_ADDR                ; low byte
    lda player1_score, y		; score ophalen
    clc
    adc #$30                    ; 0 is is tile 30 in tilemap + score = juiste tile
    sta PPU_VRAM_IO				; schrijf tile
    txa							
    clc							
    adc #PLAYER_SIZE            ; volgende speler
    tax
    iny
    cpy #PLAYER_COUNT			; check alle spelers aan de beurt
    bne @loop
    rts					
.endproc