; credit screen: komt na het victory_screen.S

; positie van de tekst 
CREDITS_ROW_TITLE   = 4
CREDITS_COL_TITLE   = 10

CREDITS_ROW_MADE_BY = 8
CREDITS_COL_MADE_BY = 12

CREDITS_ROW_NAME1   = 11
CREDITS_COL_NAME1   = 4

CREDITS_ROW_NAME2   = 13
CREDITS_COL_NAME2   = 5

CREDITS_ROW_NAME3   = 15
CREDITS_COL_NAME3   = 7

CREDITS_ROW_REF1    = 20
CREDITS_COL_REF1    = 8

CREDITS_ROW_REF2    = 21
CREDITS_COL_REF2    = 8

CREDITS_ROW_PRESS   = 26
CREDITS_COL_PRESS   = 10

.segment "RODATA"
txt_credits_title:  .byte "MICRO MAZES", 0
txt_credits_made:   .byte "MADE BY", 0
txt_credits_name1:  .byte "ALEXANDER VANNIEUWKERKE", 0
txt_credits_name2:  .byte "ARTHUR VAN DEN BERGHE", 0
txt_credits_name3:  .byte "JUSTICE CALLEWAERT", 0
txt_credits_ref1:   .byte "SPRITES / MUSIC", 0
txt_credits_ref2:   .byte "FROM MICRO MAGES", 0
txt_credits_press:  .byte "PRESS START", 0

.segment "CODE"

; enter_credits: wordt 1x uitgevoerd bij het openen van het credit screen
.proc enter_credits
	jsr ppu_off             ; renderen uit, zodat we veilig naar de PPU kunnen schrijven
	jsr hide_sprites        ; spelers uit beeld
	jsr clear_nametable     ; lege achtergrond 
	DRAW_TEXT NAMETABLE_ADDR(CREDITS_ROW_TITLE, CREDITS_COL_TITLE), txt_credits_title
	DRAW_TEXT NAMETABLE_ADDR(CREDITS_ROW_MADE_BY, CREDITS_COL_MADE_BY), txt_credits_made
	DRAW_TEXT NAMETABLE_ADDR(CREDITS_ROW_NAME1, CREDITS_COL_NAME1), txt_credits_name1
	DRAW_TEXT NAMETABLE_ADDR(CREDITS_ROW_NAME2, CREDITS_COL_NAME2), txt_credits_name2
	DRAW_TEXT NAMETABLE_ADDR(CREDITS_ROW_NAME3, CREDITS_COL_NAME3), txt_credits_name3
	DRAW_TEXT NAMETABLE_ADDR(CREDITS_ROW_REF1, CREDITS_COL_REF1), txt_credits_ref1
	DRAW_TEXT NAMETABLE_ADDR(CREDITS_ROW_REF2, CREDITS_COL_REF2), txt_credits_ref2
	DRAW_TEXT NAMETABLE_ADDR(CREDITS_ROW_PRESS, CREDITS_COL_PRESS), txt_credits_press
	rts
.endproc

.proc state_credits
	lda gamepad_new         ; Start => terug naar het startmenu
	and #PAD_START
	beq :+                  ; niet ingedrukt => niets doen
	lda #STATE_START_MENU
	jmp change_state
	:
	rts
.endproc