; gamepad_poll: this reads the gamepad state into the variable labelled "gamepad"
; only first gamecontroller??,
.segment "CODE"
.proc gamepad_poll
	; strobe the gamepad to latch current button state
	lda #1
	sta JOYPAD1
	lda #0
	sta JOYPAD1

	ldy #0
	jsr readController
	sta gamepad ; speler 1 in gamepad zetten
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
;De loop hoort bij readcontroller, zal 8 keer uitgevoerd worden per controller, voor de knoppen van controller.
@loop:;
	pha ; push accumulator op stack
	; om te switchen tussen de twee poorten van controllers 
	lda JOYPAD1, y  ;(y=0 => $4016 voor speler 1 en 3) (y=1 => $4017 voor speler 2 en 4)
	; combine low two bits and store in carry bit
	and #%00000011
	cmp #%00000001
	pla
	ror; rotate carry into gamepad variable
	inx 
	cpx #$08
	bne @loop
	rts
.endproc
; voor een eenmalige press van controller te checken (anders meerdere frames dat de knop wordt ingedrukt)
; wordt gebruikt voor pause menu (anders zou het aan en uit gaan het pause menu!!)
; gamepad wordt eig enkel maar gebruikt voor menu en pause menu... (enkel vo player 1)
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
