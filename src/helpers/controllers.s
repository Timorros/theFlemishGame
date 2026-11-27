 ;*****************************************************************
; gamepad_poll: this reads the gamepad state into the variable labelled "gamepad"
; This only reads the first gamepad, and also if DPCM samples are played they can
; conflict with gamepad reading, which may give incorrect results.
;*****************************************************************
.segment "CODE"
.proc gamepad_poll
	; strobe the gamepad to latch current button state
	lda #1
	sta JOYPAD1
	lda #0
	sta JOYPAD1

	; read 8 bytes from the interface at $4016
	ldy #0
	jsr readController
	ldx #$02
	sta PLAYER_DATA_1, x

	ldy #1
	jsr readController
	ldx #$02
	sta PLAYER_DATA_2, x

	ldy #0
	jsr readController
	ldx #$02
	sta PLAYER_DATA_3, x

	ldy #1
	jsr readController
	ldx #$02
	sta PLAYER_DATA_4, x
	rts

readController:
	ldx #0
	lda #0
@loop:
	pha
	lda JOYPAD1, y
	; combine low two bits and store in carry bit
	and #%00000011
	cmp #%00000001
	pla
	; rotate carry into gamepad variable
	ror
	inx
	cpx #$08
	bne @loop
	rts
.endproc
