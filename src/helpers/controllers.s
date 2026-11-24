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
	ldx #8
	ldy JOYPAD1
	jsr loop
	sty PLAYER_DATA_1

	ldx #8
	ldy JOYPAD2
	jsr loop
	sty PLAYER_DATA_2

	ldx #8
	ldy JOYPAD1
	jsr loop
	sty PLAYER_DATA_3

	ldx #8
	ldy JOYPAD2
	jsr loop
	sty PLAYER_DATA_4
	rts
loop:
	pha
	tya
	; combine low two bits and store in carry bit
	and #%00000011
	cmp #%00000001
	pla
	; rotate carry into gamepad variable
	ror
	dex
	bne loop
	sta gamepad1
	rts
.endproc
