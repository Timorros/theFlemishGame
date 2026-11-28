; gamepad_poll: this reads the gamepad state into the variable labelled "gamepad"
; only first gamecontroller??,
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

.proc gamepad_poll_new
	lda gamepad ; huidige stand
	sta gamepad_prev ;; bewaar die als vorige frame
	jsr gamepad_poll ; lees nieuwe state van controller
	lda gamepad_prev ;
	eor #$FF ; keer alle bits om, 1 = knop nie ingedrukt
	and gamepad ; wel ingedrukt
	; gamepad_new heeft enkel dus de eerste frame z'n bits aan van de ingedrukt knop!!!! dan weer uit...
	sta gamepad_new ; bit enkel aan bij nieuwe druk
	rts
.endproc